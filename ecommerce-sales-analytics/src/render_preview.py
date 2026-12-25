"""Render static executive preview from aggregate snapshot (optional matplotlib)."""
from pathlib import Path
import json
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
from matplotlib.ticker import FuncFormatter
import datetime as dt
from .common import ROOT
def run():
    d=json.loads((ROOT/'docs/data/snapshot.json').read_text())['datasets']
    k=d['01_executive_kpis'][0]; m=d['02_monthly_sales']; cats=d['03_category_sales'][:5]; r=d['06_rfm_segments']
    plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'text.color':'#101e30','axes.labelcolor':'#526578','xtick.color':'#526578','ytick.color':'#526578','axes.spines.right':False,'axes.spines.top':False})
    fig=plt.figure(figsize=(14.4,8.8),facecolor='#eef3f7')
    fig.text(.04,.952,'BHARATCART   /   E-COMMERCE INTELLIGENCE',fontsize=11,weight='bold',color='#006d77')
    fig.text(.04,.908,'Executive performance snapshot',fontsize=25,weight='bold')
    fig.text(.04,.875,'Synthetic Indian marketplace  •  Jan 2023 – Dec 2025  •  Delivered merchandise sales',fontsize=11,color='#526578')
    for i,(label,value,desc) in enumerate([
        ('DELIVERED ITEM SALES',f'₹{k["item_sales"]/1e7:.2f} Cr','Excludes tax and shipping'),
        ('GROSS ITEM PROFIT',f'₹{k["gross_profit"]/1e7:.2f} Cr',f'{k["gross_margin_pct"]:.2f}% weighted margin'),
        ('DELIVERED ORDERS',f'{k["delivered_orders"]:,}','From 100,000 order records'),
        ('REPEAT CUSTOMER RATE',f'{k["repeat_customer_pct"]:.2f}%','Of delivered purchasers')]):
        x=.04+i*.232
        ax=fig.add_axes([x,.71,.219,.13]);ax.set_facecolor('white');ax.set_xticks([]);ax.set_yticks([])
        for spine in ax.spines.values():spine.set_visible(False)
        ax.text(.06,.78,label,transform=ax.transAxes,fontsize=9,weight='bold',color='#526578')
        ax.text(.06,.40,value,transform=ax.transAxes,fontsize=21,weight='bold',color='#101e30')
        ax.text(.06,.14,desc,transform=ax.transAxes,fontsize=9,color='#526578')
    def panel(rect,title,subtitle):
        ax=fig.add_axes(rect);ax.set_facecolor('white')
        ax.set_title(title,loc='left',weight='bold',fontsize=13,pad=16)
        ax.text(0,1.013,subtitle,transform=ax.transAxes,fontsize=9,color='#526578')
        ax.spines['left'].set_visible(False);ax.spines['bottom'].set_color('#d6e0e9')
        ax.grid(axis='y',color='#e5ebf0',lw=.8);ax.set_axisbelow(True)
        return ax
    ax=panel([.075,.38,.505,.27],'Monthly delivered item sales','₹ crore, order placement month')
    x=[dt.date.fromisoformat(i['month_start']) for i in m];y=[i['item_sales']/1e7 for i in m]
    ax.fill_between(x,y,0,color='#b5dcd9',alpha=.55);ax.plot(x,y,c='#006d77',lw=2.5);ax.set_ylim(0,max(y)*1.14)
    ax.xaxis.set_major_locator(mdates.MonthLocator(interval=6));ax.xaxis.set_major_formatter(mdates.DateFormatter('%b %y'))
    ax=panel([.69,.38,.265,.27],'Top categories','Delivered sales, ₹ crore')
    labels=[i['category'] for i in cats][::-1];vals=[i['item_sales']/1e7 for i in cats][::-1];ax.barh(labels,vals,color='#006d77',height=.52);ax.grid(False);ax.set_xlim(0,max(vals)*1.20);ax.spines['bottom'].set_visible(False);ax.tick_params(axis='x',bottom=False,labelbottom=False)
    for i,v in enumerate(vals):ax.text(v+1,i,f'{v:.1f}',va='center',fontsize=9)
    ax=panel([.075,.092,.505,.205],'Customer segment sales','Share of delivered merchandise sales')
    rr=sorted(r,key=lambda x:x['sales_share_pct'])
    ax.barh([i['segment'] for i in rr],[i['sales_share_pct'] for i in rr],color=['#d49036' if i['segment']=='At Risk' else '#006d77' for i in rr],height=.52);ax.grid(False);ax.set_xlim(0,37);ax.spines['bottom'].set_visible(False);ax.tick_params(axis='x',bottom=False,labelbottom=False)
    for i,v in enumerate(rr):ax.text(v['sales_share_pct']+.5,i,f"{v['sales_share_pct']:.1f}%",va='center',fontsize=9)
    ax=fig.add_axes([.63,.076,.33,.23]);ax.set_facecolor('#101e30');ax.set_xticks([]);ax.set_yticks([])
    for spine in ax.spines.values():spine.set_visible(False)
    ax.text(.05,.83,'DECISIONS TO TEST',transform=ax.transAxes,weight='bold',fontsize=11,color='#a6d5d8')
    ax.text(.05,.59,'66.54% sales concentration',transform=ax.transAxes,weight='bold',fontsize=13,color='white')
    ax.text(.05,.44,'Electronics + Appliances; low margins.',transform=ax.transAxes,fontsize=10,color='#c8d6e1')
    ax.text(.05,.25,'42.87% late completed shipments',transform=ax.transAxes,weight='bold',fontsize=12,color='white')
    ax.text(.05,.10,'Prioritize high-volume service improvements.',transform=ax.transAxes,fontsize=10,color='#c8d6e1')
    fig.text(.04,.025,'Source: uploaded synthetic dataset | Snapshot chart, not a Power BI screenshot | Nenavath Chandu',fontsize=9,color='#526578')
    dest=ROOT/'docs/assets/executive_snapshot.png';dest.parent.mkdir(exist_ok=True);fig.savefig(dest,dpi=140,bbox_inches='tight',pad_inches=.16);plt.close(fig)
if __name__=='__main__':run()
