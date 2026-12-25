"""MySQL 8 pipeline. Full-refresh into a dedicated schema, with a transaction and strict input checks."""
import argparse, logging, os, re, tempfile, shutil
from pathlib import Path
from .common import ROOT,SQL,SCHEMA,TABLES,rows,source_digest,read_statements,export_queries,publish_bundle
LOGGER=logging.getLogger('ecommerce')

def run(args):
    import pymysql
    from dotenv import load_dotenv
    load_dotenv(ROOT/'.env')
    db=args.database or os.getenv('MYSQL_DATABASE','ecommerce_sales_portfolio')
    if not re.fullmatch(r'[A-Za-z][A-Za-z0-9_]{0,63}',db): raise ValueError('Invalid database name')
    source=Path(args.source)
    conn=pymysql.connect(host=os.getenv('MYSQL_HOST','127.0.0.1'),port=int(os.getenv('MYSQL_PORT','3306')),
      user=os.getenv('MYSQL_USER','root'),password=os.getenv('MYSQL_PASSWORD',''),charset='utf8mb4',autocommit=False)
    cur=conn.cursor()
    try:
        cur.execute("SET SESSION sql_mode='STRICT_ALL_TABLES,NO_ZERO_DATE,NO_ZERO_IN_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION'")
        # Advisory lock prevents overlapping local jobs.
        cur.execute("SELECT GET_LOCK(%s, 10)",('bharatcart:'+db,))
        if cur.fetchone()[0]!=1: raise RuntimeError('Another refresh owns the database lock')
        if not args.export_only:
            if db!='ecommerce_sales_portfolio' and not args.allow_custom_database:
                raise ValueError('Custom DB requires --allow-custom-database; use dedicated schema to protect learning DB')
            cur.execute(f'CREATE DATABASE IF NOT EXISTS `{db}` CHARACTER SET utf8mb4')
        conn.select_db(db)
        counts={}
        if not args.export_only:
            for name in ['02_create_tables.sql','03_create_staging_tables.sql']:
                for stmt in read_statements(SQL/name): cur.execute(stmt)
            nonempty=[]
            for t in TABLES:
                cur.execute(f'SELECT EXISTS(SELECT 1 FROM `{t}` LIMIT 1) OR EXISTS(SELECT 1 FROM `stg_{t}` LIMIT 1)')
                if cur.fetchone()[0]:nonempty.append(t)
            if nonempty and not args.replace:
                raise RuntimeError(f'Existing records in {nonempty}. Refusing overwrite. Use --export-only or explicitly --replace in dedicated DB.')
            if args.replace and db!='ecommerce_sales_portfolio':
                raise ValueError('--replace supported only in ecommerce_sales_portfolio to protect other databases.')
            conn.begin()
            if args.replace:
                for t in reversed(TABLES):
                    cur.execute(f'DELETE FROM `{t}`');cur.execute(f'DELETE FROM `stg_{t}`')
            for t in TABLES:
                cols=list(SCHEMA[t]['columns'])
                query=f'INSERT INTO `stg_{t}` ('+', '.join(f'`{c}`' for c in cols)+') VALUES ('+', '.join(['%s']*len(cols))+')'
                batch=[]; count=0
                for row in rows(source,t):
                    batch.append(row);count+=1
                    if len(batch)>=2000:cur.executemany(query,batch);batch.clear()
                if batch:cur.executemany(query,batch)
                pk=SCHEMA[t]['pk'];cur.execute(f'SELECT COUNT(*),COUNT(DISTINCT TRIM(`{pk}`)) FROM `stg_{t}`')
                total,unique=cur.fetchone()
                if (total,unique)!=(count,count): raise ValueError(f'{t} duplicate key or count mismatch')
                counts[t]=count
                LOGGER.info('Staged %s: %s rows',t,count)
            for stmt in read_statements(SQL/'06_data_cleaning.sql'):cur.execute(stmt)
            for t,count in counts.items():
                cur.execute(f'SELECT COUNT(*) FROM `{t}`')
                if cur.fetchone()[0]!=count:raise ValueError(f'{t} final count mismatch')
            cur.execute(read_statements(SQL/'07_data_validation.sql')[0]);qa=[dict(check_name=a,violations=int(b),severity='warning' if a.startswith('warning_') else 'error') for a,b in cur.fetchall()]
            if any(r['violations'] and r['severity']=='error' for r in qa): raise ValueError(f'Hard quality checks failed: {qa}')
            conn.commit()
            for stmt in read_statements(SQL/'08_analytical_views.sql'):cur.execute(stmt)
        else:
            for t in TABLES:
                cur.execute(f'SELECT COUNT(*) FROM `{t}`');counts[t]=cur.fetchone()[0]
            cur.execute(read_statements(SQL/'07_data_validation.sql')[0]);qa=[dict(check_name=a,violations=int(b),severity='warning' if a.startswith('warning_') else 'error') for a,b in cur.fetchall()]
            if any(r['violations'] and r['severity']=='error' for r in qa): raise ValueError(f'Hard quality checks failed: {qa}')
        out=Path(args.out);out.mkdir(parents=True,exist_ok=True)
        provenance={'engine':'MySQL','source_sha256':None if args.export_only else source_digest(source),'analysis_as_of':'2025-12-31','row_counts':counts,'synthetic':True}
        # Build and validate artifacts in temp folder, then replace files only if all queries pass.
        with tempfile.TemporaryDirectory(dir=out.parent) as folder:
            results=export_queries(conn,folder);publish_bundle(results,folder,qa,provenance)
            for f in Path(folder).iterdir():shutil.move(str(f),str(out/f.name))
        LOGGER.info('Validated exports: %s',out)
    except Exception:
        conn.rollback();raise
    finally:
        cur.close();conn.close()

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--source',default=str(ROOT/'data/raw'),help='Original ZIP or extracted folder')
    p.add_argument('--database',help='Override safe default')
    p.add_argument('--out',default=str(ROOT/'docs/data'))
    p.add_argument('--replace',action='store_true',help='Explicit full refresh in dedicated DB only')
    p.add_argument('--allow-custom-database',action='store_true')
    p.add_argument('--export-only',action='store_true',help='Read existing fully built database/views; no load')
    args=p.parse_args();logging.basicConfig(level=logging.INFO,format='%(asctime)s %(levelname)s %(message)s')
    run(args)
if __name__=='__main__': main()
