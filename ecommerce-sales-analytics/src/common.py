"""Shared source contract, export and statistical calculations."""
from pathlib import Path
from contextlib import contextmanager
import csv, datetime as dt, hashlib, io, json, math, re, zipfile
from decimal import Decimal, InvalidOperation
from statistics import NormalDist

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = json.loads((ROOT/'src/schema.json').read_text())
TABLES = tuple(SCHEMA)
SQL = ROOT/'sql'

@contextmanager
def open_csv(source, table):
    source = Path(source)
    if source.is_dir():
        with (source/f'{table}.csv').open(encoding='utf-8-sig', newline='') as f:
            yield f
    else:
        with zipfile.ZipFile(source) as z:
            names = [n for n in z.namelist() if Path(n).name == f'{table}.csv']
            if len(names)!=1: raise ValueError(f'Expected exactly one {table}.csv in ZIP')
            with io.TextIOWrapper(z.open(names[0]),encoding='utf-8-sig',newline='') as f:
                yield f

def source_digest(source):
    source=Path(source); h=hashlib.sha256()
    files=[source] if source.is_file() else [source/f'{t}.csv' for t in TABLES]
    for p in files:
        if source.is_dir(): h.update(p.name.encode())
        with p.open('rb') as f:
            for chunk in iter(lambda:f.read(1024*1024),b''): h.update(chunk)
    return h.hexdigest()

def validate_value(value, spec):
    v=value.strip()
    if not v:
        if not spec['nullable']: raise ValueError('required field is blank')
        return
    kind=spec['type']; sql=spec['sql']
    if kind=='date': dt.date.fromisoformat(v)
    elif kind=='time': dt.time.fromisoformat(v)
    elif kind=='bool':
        if v.lower() not in ('true','false'): raise ValueError('expected true/false')
    elif kind in ('int','decimal'):
        try: x=Decimal(v)
        except InvalidOperation as e: raise ValueError('invalid numeric value') from e
        if not x.is_finite(): raise ValueError('non-finite number')
        if kind=='int' and (x!=x.to_integral_value() or not 0<=x<=4294967295):
            raise ValueError('expected unsigned integer in range')
        if kind=='decimal':
            p,s=map(int,re.search(r'\((\d+),(\d+)\)',sql).groups())
            if abs(x)>=Decimal(10)**(p-s) or x!=x.quantize(Decimal(1).scaleb(-s)): raise ValueError('decimal precision/scale overflow')
    else:
        size=int(re.search(r'\((\d+)\)',sql).group(1))
        if len(v)>size: raise ValueError('text too long')

def rows(source,table):
    contract=SCHEMA[table]['columns']; keys=list(contract)
    with open_csv(source,table) as f:
        reader=csv.reader(f)
        header=next(reader,None)
        if header!=keys: raise ValueError(f'{table} header differs; expected {keys}, got {header}')
        for line,row in enumerate(reader,2):
            if len(row)!=len(keys): raise ValueError(f'{table}:{line} column count')
            for k,v in zip(keys,row):
                try: validate_value(v,contract[k])
                except (ValueError,ArithmeticError) as e: raise ValueError(f'{table}:{line}:{k}: {e}') from e
            yield tuple(v if v!='' else None for v in row)

def read_statements(path):
    # All bundled DDL/DML contains no semicolon inside a string; skip full comment lines.
    return [s.strip() for s in '\n'.join(l for l in path.read_text().splitlines() if not l.lstrip().startswith('--')).split(';') if s.strip()]

def convert(o):
    if isinstance(o,Decimal): return float(o)
    if isinstance(o,(dt.date,dt.datetime,dt.time)): return o.isoformat()
    raise TypeError(str(type(o)))

def dump_json(path,value):
    path.write_text(json.dumps(value,default=convert,ensure_ascii=False,indent=2,allow_nan=False),encoding='utf8')

def export_queries(conn,out):
    out=Path(out); out.mkdir(parents=True,exist_ok=True)
    datasets={}
    for file in sorted((SQL/'analysis').glob('*.sql')):
        cur=conn.cursor()
        cur.execute(read_statements(file)[0]); cols=[c[0] for c in cur.description]; result=cur.fetchall(); cur.close()
        values=[dict(zip(cols,row)) for row in result]
        # Decimal and ISO date serialization consistent for CSV and JS.
        datasets[file.stem]=json.loads(json.dumps(values,default=convert))
        with (out/f'{file.stem}.csv').open('w',encoding='utf8',newline='') as f:
            writer=csv.writer(f);writer.writerow(cols);writer.writerows(result)
    return datasets

def statistical_summary(datasets):
    """Descriptive association + illustrative model-based normal approximation; not causal inference."""
    d={r['delivery_group']:r for r in datasets['16_delivery_returns']}
    a,b=d['Delayed'],d['On time']; n1,n0=a['completed_shipments'],b['completed_shipments']; x1,x0=a['returned_orders'],b['returned_orders']
    p1,p0=x1/n1,x0/n0; diff=p1-p0
    se=math.sqrt(p1*(1-p1)/n1+p0*(1-p0)/n0)
    pooled=(x1+x0)/(n1+n0); null_se=math.sqrt(pooled*(1-pooled)*(1/n1+1/n0))
    z=diff/null_se if null_se else 0
    p=math.erfc(abs(z)/math.sqrt(2))
    r={a['delivery_group']:a for a in datasets['15_review_performance']}
    x,y=r['Delayed'],r['On time']
    def mean_var(a):
        n=a['reviewed_orders']; mean=a['rating_sum']/n
        var=max(0,(a['rating_sum_squares']-n*mean**2)/(n-1)) if n>1 else 0
        return mean,var,n
    m1,v1,nr1=mean_var(x);m0,v0,nr0=mean_var(y); rd=m1-m0
    rse=math.sqrt(v1/nr1+v0/nr0)
    return {'return_rate_comparison':{'delayed_n':n1,'on_time_n':n0,'delayed_rate_pct':100*p1,'on_time_rate_pct':100*p0,'difference_pp':100*diff,'ci95_low_pp':100*(diff-1.96*se),'ci95_high_pp':100*(diff+1.96*se),'two_sided_p_value':p,'method':'Two-proportion z test (pooled null variance); unpooled normal CI'},
            'review_rating_comparison':{'delayed_reviewed_orders':nr1,'on_time_reviewed_orders':nr0,'delayed_mean':m1,'on_time_mean':m0,'difference_stars':rd,'ci95_low':rd-1.96*rse,'ci95_high':rd+1.96*rse,'method':'Order-level verified-review mean, approximate independent-sample normal CI'},
            'caveats':'Synthetic observed data; intervals and p-values are demonstrations under independence assumptions, not real-market inference. Repeated customers and selection into reviews violate or weaken assumptions; no causal claims.'}

def validate_outputs(d):
    k=d['01_executive_kpis'][0]
    assert abs(sum(x['item_sales'] for x in d['03_category_sales'])-k['item_sales'])<.1, 'Category reconciliation'
    assert abs(sum(x['item_sales'] for x in d['02_monthly_sales'])-k['item_sales'])<.5, 'Monthly reconciliation'
    assert sum(x['customers'] for x in d['06_rfm_segments'])==k['registered_customers'], 'RFM population reconciliation'
    assert abs(sum(x['item_sales'] for x in d['06_rfm_segments'])-k['item_sales'])<.5, 'RFM money reconciliation'
    assert sum(x['order_records'] for x in d['20_order_status'])==k['total_orders'], 'Order status reconciliation'
    assert all(x['active_customers']<=x['cohort_size'] for x in d['07_cohort_retention']), 'Cohort bounds'
    assert all(x['active_customers']==x['cohort_size'] for x in d['07_cohort_retention'] if x['month_number']==0), 'Cohort month zero'
    assert abs(sum(x['net_collections'] for x in d['10_payment_methods'])-k['net_collections'])<.1, 'Payment reconciliation'

def publish_bundle(datasets,out,quality,provenance):
    validate_outputs(datasets)
    stats=statistical_summary(datasets)
    payload={'datasets':datasets,'statistics':stats,'quality':quality,'provenance':provenance}
    dump_json(Path(out)/'snapshot.json',payload)
    # JS wrapper works when opening index.html directly or in GitHub Pages; escape HTML delimiters.
    text=json.dumps(payload,ensure_ascii=False,allow_nan=False).replace('<','\\u003c')
    (Path(out)/'dashboard-data.js').write_text('window.BHARATCART_DATA = '+text+';\n',encoding='utf8')
    dump_json(Path(out)/'statistics.json',stats)
    dump_json(Path(out)/'quality.json',quality)
    return stats
