"""Portable QA harness: run the same analytical SELECTs against uploaded source in SQLite.
Not a substitute for MySQL DDL/integration testing; decimal type and optimizer differ.
"""
import argparse,datetime as dt,sqlite3, tempfile, pathlib, re
from .common import ROOT,SQL,TABLES,SCHEMA,rows,read_statements,source_digest,export_queries,publish_bundle

def date(x):return dt.date.fromisoformat(str(x)[:10]) if x is not None else None
def datediff(a,b):return (date(a)-date(b)).days if a is not None and b is not None else None

def run(source,out):
    c=sqlite3.connect(':memory:')
    c.create_function('DATE_FORMAT',2,lambda x,f:date(x).strftime(f) if x else None)
    c.create_function('DATEDIFF',2,datediff)
    c.create_function('YEAR',1,lambda x:date(x).year)
    c.create_function('MONTH',1,lambda x:date(x).month)
    c.create_function('QUARTER',1,lambda x:(date(x).month-1)//3+1)
    counts={}
    for t in TABLES:
        cols=SCHEMA[t]['columns'];types={'int':'INTEGER','decimal':'REAL','bool':'INTEGER'}
        c.execute(f'CREATE TABLE `{t}` ('+', '.join(f'`{k}` {types.get(v["type"],"TEXT")}' for k,v in cols.items())+')')
        def convert_row(row):
            vals=[]
            for v,spec in zip(row,cols.values()):
                if v is None or not v.strip(): vals.append(None)
                elif spec['type']=='int': vals.append(int(float(v)))
                elif spec['type']=='decimal':vals.append(float(v))
                elif spec['type']=='bool':vals.append(int(v.lower()=='true'))
                else:vals.append(v.strip())
            return vals
        c.executemany(f'INSERT INTO `{t}` VALUES ('+','.join('?' for _ in cols)+')',(convert_row(row) for row in rows(source,t)))
        pk=SCHEMA[t]['pk'];c.execute(f'CREATE UNIQUE INDEX ix_{t}_pk ON `{t}`(`{pk}`)')
        for k,parent in SCHEMA[t]['foreign_keys'].items():
            c.execute(f'CREATE INDEX ix_{t}_{k} ON `{t}`(`{k}`)')
            orphan=c.execute(f'SELECT COUNT(*) FROM `{t}` t LEFT JOIN `{parent}` p ON t.`{k}`=p.`{SCHEMA[parent]["pk"]}` WHERE t.`{k}` IS NOT NULL AND p.`{SCHEMA[parent]["pk"]}` IS NULL').fetchone()[0]
            if orphan:raise ValueError(f'{t}.{k} orphans {orphan}')
        counts[t]=c.execute(f'SELECT COUNT(*) FROM `{t}`').fetchone()[0]
        print('Loaded',t,counts[t],flush=True)
    for stmt in read_statements(SQL/'08_analytical_views.sql'):c.execute(stmt.replace('CREATE OR REPLACE VIEW','CREATE VIEW'))
    qa=[dict(check_name=a,violations=int(b),severity='warning' if a.startswith('warning_') else 'error') for a,b in c.execute(read_statements(SQL/'07_data_validation.sql')[0]).fetchall()]
    print(qa,flush=True)
    if any(r['violations'] and r['severity']=='error' for r in qa):raise ValueError('Quality checks failed')
    data=export_queries(c,out)
    publish_bundle(data,out,qa,{'engine':'SQLite reference harness (MySQL analytical SELECTs + date adapters)','source_sha256':source_digest(source),'analysis_as_of':'2025-12-31','row_counts':counts,'synthetic':True})
    c.close(); print('Export complete',flush=True)
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--source',required=True);p.add_argument('--out',default=str(ROOT/'docs/data'))
    a=p.parse_args();run(a.source,a.out)
