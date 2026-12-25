"""Generate a source-controlled PBIP draft from validated aggregate data.
Native load/visual rendering must be verified in Power BI Desktop on Windows.
Embedded aggregate snapshot needs no source path or credentials.
"""
import argparse, hashlib, json
from pathlib import Path
from .common import ROOT
BASE='https://developer.microsoft.com/json-schemas/fabric/'
def put(path,obj):
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text(json.dumps(obj,indent=2,ensure_ascii=False,allow_nan=False)+'\n',encoding='utf8')
def schema(path):return BASE+path+'/schema.json'
def m_value(x):
    if x is None:return 'null'
    if isinstance(x,bool):return str(x).lower()
    if isinstance(x,(int,float)):return repr(x)
    return '"'+str(x).replace('#(', '#(#)(').replace('"','""')+'"'
def make_table(name,data,measures):
    if not data:raise ValueError(f'No rows for native model {name}')
    keys=list(data[0]); c=[]; mt=[]
    for k in keys:
        sample=[r[k] for r in data if r[k] is not None]
        dt,typ=('int64','Int64.Type') if sample and all(isinstance(v,int) for v in sample) else ('double','type number') if sample and all(isinstance(v,(float,int)) for v in sample) else ('string','type text')
        mt.append('{'+m_value(k)+', '+typ+'}')
        col={'name':k,'dataType':dt,'sourceColumn':k,'summarizeBy':'none' if dt=='string' or k in ['year','month_number','sales_rank'] else 'sum'}
        if dt=='double':col['formatString']='0.00'
        c.append(col)
    expression=['let','    Source = #table({'+', '.join(m_value(k) for k in keys)+'}, {']
    expression+=['        {'+', '.join(m_value(r[k]) for k in keys)+'}'+(',' if i<len(data)-1 else '') for i,r in enumerate(data)]
    expression+=['    }),','    Typed = Table.TransformColumnTypes(Source, {'+', '.join(mt)+'}, "en-US")','in','    Typed']
    out={'name':name,'columns':c,'partitions':[{'name':name,'mode':'import','source':{'type':'m','expression':expression}}]}
    if measures:out['measures']=[{'name':n,'expression':v[0],'formatString':v[1]} for n,v in measures.items()]
    return out

def build(snapshot,output):
    d=json.loads(Path(snapshot).read_text())['datasets'];out=Path(output);out.mkdir(parents=True,exist_ok=True)
    mapping={'Monthly':'02_monthly_sales','CategoryYear':'04_category_year','Yearly':'24_yearly_sales','KPI':'01_executive_kpis','RFM':'06_rfm_segments','Cohort':'07_cohort_retention','Category':'03_category_sales','Discounts':'09_discount_analysis','ReturnsByCategory':'14_category_return_rate','Warehouses':'11_warehouse_performance','Shipping':'12_shipping_methods','Payments':'10_payment_methods','ReturnReasons':'13_return_reasons','Reviews':'15_review_performance','DeliveryReturns':'16_delivery_returns','Marketing':'17_marketing_channel','Acquisition':'22_customer_acquisition'}
    tables={k:d[v] for k,v in mapping.items()}; tables['Monthly']=[dict(r,year=int(r['month_start'][:4])) for r in tables['Monthly']];tables['Year']=[{'year':r['year']} for r in tables['Yearly']]
    fm='₹0.00" Cr"';fc='#,0';fp='0.00%'
    measures={
    'Monthly':{'Item Sales Cr':('DIVIDE(SUM(Monthly[item_sales]),10000000)',fm),'Gross Profit Cr':('DIVIDE(SUM(Monthly[gross_profit]),10000000)',fm),'Delivered Orders':('SUM(Monthly[delivered_orders])',fc),'AOV':('DIVIDE(SUM(Monthly[delivered_order_value]),SUM(Monthly[delivered_orders]))','₹#,0'),'Gross Margin':('DIVIDE(SUM(Monthly[gross_profit]),SUM(Monthly[item_sales]))',fp)},
    'CategoryYear':{'Category Sales Cr':('DIVIDE(SUM(CategoryYear[item_sales]),10000000)',fm),'Category Profit Cr':('DIVIDE(SUM(CategoryYear[gross_profit]),10000000)',fm),'Category Margin':('DIVIDE(SUM(CategoryYear[gross_profit]),SUM(CategoryYear[item_sales]))',fp)},
    'KPI':{'Purchasers':('SUM(KPI[purchasing_customers])',fc),'Repeat Rate':('DIVIDE(SUM(KPI[repeat_customers]),SUM(KPI[purchasing_customers]))',fp),'Collections Cr':('DIVIDE(SUM(KPI[net_collections]),10000000)',fm),'Delay Rate':('DIVIDE(SUM(KPI[delayed_shipments]),SUM(KPI[completed_shipments]))',fp),'Refunds Cr':('DIVIDE(SUM(KPI[refunds]),10000000)',fm)},
    'RFM':{'Segment Customers':('SUM(RFM[customers])',fc),'Segment Sales Cr':('DIVIDE(SUM(RFM[item_sales]),10000000)',fm),'Segment Sales Share':('DIVIDE(SUM(RFM[item_sales]),CALCULATE(SUM(RFM[item_sales]),ALL(RFM[segment])))',fp)},
    'Cohort':{'Retention':('DIVIDE(SUM(Cohort[active_customers]),SUM(Cohort[cohort_size]))',fp)},
    'Category':{'Sales Cr':('DIVIDE(SUM(Category[item_sales]),10000000)',fm),'Profit Cr':('DIVIDE(SUM(Category[gross_profit]),10000000)',fm),'Margin':('DIVIDE(SUM(Category[gross_profit]),SUM(Category[item_sales]))',fp)},
    'Discounts':{'Band Margin':('DIVIDE(SUM(Discounts[gross_profit]),SUM(Discounts[item_sales]))',fp)},
    'ReturnsByCategory':{'Return Request Rate':('DIVIDE(SUM(ReturnsByCategory[requested_return_pairs]),SUM(ReturnsByCategory[fulfilled_order_product_pairs]))',fp)},
    'Warehouses':{'Warehouse Delay Rate':('DIVIDE(SUM(Warehouses[delayed_shipments]),SUM(Warehouses[completed_shipments]))',fp)},
    'Shipping':{'Method Delay Rate':('DIVIDE(SUM(Shipping[delayed_shipments]),SUM(Shipping[completed_shipments]))',fp)},
    'Payments':{'Payment Net Cr':('DIVIDE(SUM(Payments[net_collections]),10000000)',fm)},
    'ReturnReasons':{'Return Requests':('SUM(ReturnReasons[return_records])',fc)},
    'Reviews':{'Mean Rating':('DIVIDE(SUM(Reviews[rating_sum]),SUM(Reviews[reviewed_orders]))','0.00')},
    'DeliveryReturns':{'Order Return Rate':('DIVIDE(SUM(DeliveryReturns[returned_orders]),SUM(DeliveryReturns[completed_shipments]))',fp)},
    'Marketing':{'ROAS':('DIVIDE(SUM(Marketing[attributed_order_value]),SUM(Marketing[campaign_cost]))','0.00"x"'),'Spend Cr':('DIVIDE(SUM(Marketing[campaign_cost]),10000000)',fm)},
    'Acquisition':{'Acquired Purchasers':('SUM(Acquisition[delivered_customers])',fc),'Acquisition Repeat Rate':('DIVIDE(SUM(Acquisition[repeat_customers]),SUM(Acquisition[delivered_customers]))',fp)}}
    relations=[{'name':'year_'+n,'fromTable':n,'fromColumn':'year','toTable':'Year','toColumn':'year','crossFilteringBehavior':'oneDirection'} for n in ['Monthly','CategoryYear','Yearly']]
    model={'name':'BharatCart','compatibilityLevel':1567,'model':{'culture':'en-US','defaultPowerBIDataSourceVersion':'powerBI_V3','sourceQueryCulture':'en-US','tables':[make_table(n,r,measures.get(n)) for n,r in tables.items()],'relationships':relations,'annotations':[{'name':'PBI_QueryOrder','value':json.dumps(list(tables))}]}}
    mod=out/'BharatCart.SemanticModel';report=out/'BharatCart.Report';defs=report/'definition'
    put(out/'BharatCart.pbip',{'$schema':schema('pbip/pbipProperties/1.0.0'),'version':'1.0','artifacts':[{'report':{'path':'BharatCart.Report'}}],'settings':{'enableAutoRecovery':True}})
    put(mod/'definition.pbism',{'version':'1.0','settings':{}});put(mod/'model.bim',model)
    put(report/'definition.pbir',{'$schema':schema('item/report/definitionProperties/2.0.0'),'version':'4.0','datasetReference':{'byPath':{'path':'../BharatCart.SemanticModel'}}})
    put(defs/'version.json',{'$schema':schema('item/report/definition/versionMetadata/1.0.0'),'version':'2.0.0'})
    put(defs/'report.json',{'$schema':schema('item/report/definition/report/3.0.0'),'themeCollection':{},'settings':{}})
    pages=[]
    def proj(table,prop,is_measure=False):
        assert table in tables
        assert (prop in measures.get(table,{}) if is_measure else prop in tables[table][0]),(table,prop)
        return {'field':{'Measure' if is_measure else 'Column':{'Expression':{'SourceRef':{'Entity':table}},'Property':prop}},'queryRef':table+'.'+prop,'nativeQueryRef':prop,'active':True}
    def page(title,visuals):
        pid='ReportSection'+hashlib.sha1(title.encode()).hexdigest()[:20];pages.append(pid);folder=defs/'pages'/pid
        put(folder/'page.json',{'$schema':schema('item/report/definition/page/2.0.0'),'name':pid,'displayName':title,'displayOption':'FitToPage','height':720,'width':1280})
        for i,(typ,title,rect,roles) in enumerate(visuals):
            vid=hashlib.sha1((pid+title+str(i)).encode()).hexdigest()[:20];x,y,w,h=rect
            assert x>=0 and y>=0 and x+w<=1280 and y+h<=720
            query={'queryState':{role:{'projections':[proj(*p) for p in props]} for role,props in roles.items()}}
            p={'show':{'expr':{'Literal':{'Value':'true'}}},'text':{'expr':{'Literal':{'Value':"'"+title.replace("'","''")+"'"}}}}
            v={'$schema':schema('item/report/definition/visualContainer/2.7.0'),'name':vid,'position':{'x':x,'y':y,'z':i*1000,'width':w,'height':h,'tabOrder':i*1000},'visual':{'visualType':typ,'query':query,'visualContainerObjects':{'title':[{'properties':p}]}}}
            put(folder/'visuals'/vid/'visual.json',v)
    def card(t,p,x,y,w=290,h=110):return ('card',p,(x,y,w,h),{'Values':[(t,p,True)]})
    def chart(t,c,p,title,rect,typ='clusteredBarChart'):return (typ,title,rect,{'Category':[(t,c,False)],'Y':[(t,p,True)]})
    page('01 Executive sales | 2023–2025',[('slicer','Year',(20,12,220,98),{'Values':[('Year','year',False)]}),card('Monthly','Item Sales Cr',255,12,240,98),card('Monthly','Gross Profit Cr',505,12,240,98),card('Monthly','Delivered Orders',755,12,240,98),card('Monthly','AOV',1005,12,250,98),chart('Monthly','month_start','Item Sales Cr','Monthly delivered sales',(20,125,755,315),'lineChart'),chart('CategoryYear','category','Category Sales Cr','Category sales',(795,125,460,575)),chart('Monthly','month_start','Gross Margin','Monthly weighted margin',(20,455,755,245),'lineChart')])
    page('02 Customers | Full-history snapshot',[card('KPI','Purchasers',20,15,290,100),card('KPI','Repeat Rate',325,15,290,100),chart('RFM','segment','Segment Customers','Customer segments',(20,135,605,275)),chart('RFM','segment','Segment Sales Cr','Delivered sales by segment',(640,135,615,275)),('pivotTable','Cohort retention matrix',(20,425,1235,275),{'Rows':[('Cohort','cohort_month',False)],'Columns':[('Cohort','month_number',False)],'Values':[('Cohort','Retention',True)]})])
    page('03 Products & pricing',[chart('Category','category','Profit Cr','Gross item profit by category',(20,20,610,330)),chart('Category','category','Margin','Weighted margin by category',(645,20,610,330)),chart('Discounts','discount_band','Band Margin','Margin by discount band',(20,365,610,330)),chart('ReturnsByCategory','category','Return Request Rate','Return requests by category',(645,365,610,330))])
    page('04 Operations & payments',[card('KPI','Collections Cr',20,15,390,100),card('KPI','Refunds Cr',430,15,390,100),card('KPI','Delay Rate',840,15,415,100),chart('Warehouses','warehouse_city','Warehouse Delay Rate','Late delivery rate by warehouse',(20,130,610,270)),chart('Payments','payment_method','Payment Net Cr','Net collections by payment method',(645,130,610,270)),chart('ReturnReasons','return_reason','Return Requests','Item return reasons',(20,415,610,285)),chart('Reviews','delivery_group','Mean Rating','Verified review order mean by delivery outcome',(645,415,610,285),'clusteredColumnChart')])
    page('05 Marketing',[chart('Marketing','channel','ROAS','Reported return on ad spend',(20,20,610,330)),chart('Marketing','channel','Spend Cr','Estimated media spend',(645,20,610,330)),chart('Acquisition','acquisition_channel','Acquired Purchasers','Delivered purchasers by acquisition channel',(20,365,610,330)),chart('Acquisition','acquisition_channel','Acquisition Repeat Rate','Repeat rate by acquisition channel',(645,365,610,330))])
    put(defs/'pages/pages.json',{'$schema':schema('item/report/definition/pagesMetadata/1.0.0'),'pageOrder':pages,'activePageName':pages[0]})
    (out.parent/'measures.dax').write_text('// Add each measure to its specified table.\n'+'\n\n'.join('// Table: '+t+'\n'+'\n'.join(n+' = '+v[0] for n,v in ms.items()) for t,ms in measures.items()),encoding='utf8')
    print(f'Generated PBIP draft: {len(pages)} pages; {len(tables)} aggregate model tables.')
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--snapshot',default=str(ROOT/'docs/data/snapshot.json'));p.add_argument('--out',default=str(ROOT/'powerbi/BharatCart'));a=p.parse_args();build(a.snapshot,a.out)
