"""Small independent synthetic fixture for MySQL CI (not derived from private raw files)."""
import csv, sys
from pathlib import Path
from src.common import SCHEMA
def write(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=True)
    def fill(t,**v):
        base={}
        for k,s in SCHEMA[t]['columns'].items():
            base[k]={'text':'Example','int':1,'decimal':'1.00','date':'2025-01-01','time':'10:00:00','bool':'True'}[s['type']]
            if s['nullable']:base[k]=''
        base.update(v);return base
    d={t:[] for t in SCHEMA}
    for c in ['C1','C2','C3']:
        d['customers'].append(fill('customers',customer_id=c,gender='Male',state='Telangana',city='Hyderabad',pincode_prefix='500',age_group='25-34',customer_segment='Regular',acquisition_channel='Search',customer_status='Active',loyalty_tier='Bronze',total_spend='0',total_orders='0',average_order_value='0'))
    for id,cat in [('P1','Electronics'),('P2','Fashion')]:
        d['products'].append(fill('products',product_id=id,product_name='Product '+id,category=cat,subcategory=cat,brand='Test',price='100',cost_price='60',rating_count=2,stock_quantity=10,rating_average='4.0',return_rate_baseline='0.02'))
    d['marketing_campaigns'].append(fill('marketing_campaigns',campaign_id='M1',campaign_name='Test sale',channel='Search',campaign_cost='20',revenue_generated='220',conversions=2,impressions=100,clicks=20,roi='10'))
    specs=[('O1','C1','P1','Delivered','2025-01-01',0,5),('O2','C1','P2','Delivered','2025-02-01',1,2),('O3','C2','P1','Returned','2025-03-01',1,2),('O4','C2','P2','Delivered','2025-04-01',0,4)]
    for i,(oid,cid,pid,status,date,late,rating) in enumerate(specs,1):
        d['orders'].append(fill('orders',order_id=oid,customer_id=cid,order_date=date,order_status=status,delivery_city='Hyderabad',delivery_state='Telangana',subtotal='100',shipping_fee='5',tax_amount='5',final_amount='110',campaign_id='M1',discount_percentage='0'))
        d['order_items'].append(fill('order_items',order_item_id='I'+str(i),order_id=oid,product_id=pid,quantity=1,unit_price='100',discount_percentage='0',item_revenue='100',item_cost='60',profit='40'))
        d['payments'].append(fill('payments',payment_id='PY'+str(i),order_id=oid,payment_date=date,payment_method='UPI',payment_status='Refunded' if status=='Returned' else 'Success',amount_paid='110',refund_amount='110' if status=='Returned' else '0',transaction_fee='1'))
        from datetime import date as D,timedelta
        day=D.fromisoformat(date)
        d['shipments'].append(fill('shipments',shipment_id='S'+str(i),order_id=oid,warehouse_city='Hyderabad',delivery_city='Hyderabad',shipping_method='Standard',dispatch_date=date,expected_delivery_date=str(day+timedelta(days=1)),actual_delivery_date=str(day+timedelta(days=1+late)),delivery_days=str(1+late),delayed_flag=late,delivery_status='Delivered then Returned' if status=='Returned' else 'Delivered'))
        d['customer_reviews'].append(fill('customer_reviews',review_id='RV'+str(i),order_id=oid,customer_id=cid,product_id=pid,review_date=str(day+timedelta(days=3)),rating=rating,review_sentiment='Positive',verified_purchase='True'))
    d['returns'].append(fill('returns',return_id='R1',order_id='O3',customer_id='C2',product_id='P1',return_date='2025-03-05',return_reason='Size issue',refund_amount='100',return_status='Refund Completed'))
    for t,x in d.items():
        with (out/f'{t}.csv').open('w',encoding='utf8',newline='') as f:
            w=csv.DictWriter(f,fieldnames=list(SCHEMA[t]['columns']));w.writeheader();w.writerows(x)
if __name__=='__main__':write(sys.argv[1])
