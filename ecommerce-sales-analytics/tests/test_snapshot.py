import json, re, unittest
from pathlib import Path
from src.common import ROOT, validate_outputs, statistical_summary, validate_value
class SnapshotTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):cls.snapshot=json.loads((ROOT/'docs/data/snapshot.json').read_text());cls.d=cls.snapshot['datasets']
    def test_reconciliation(self):validate_outputs(self.d)
    def test_quality(self):
        self.assertFalse(any(x['violations'] for x in self.snapshot['quality'] if x['severity']=='error'))
    def test_public_grain(self):
        for rows in self.d.values():
            for row in rows:self.assertFalse({'customer_id','order_id','payment_id','shipment_id','review_id','return_id'}&set(row))
    def test_stats_range(self):
        s=statistical_summary(self.d)['return_rate_comparison'];self.assertLessEqual(s['ci95_low_pp'],s['difference_pp']);self.assertGreaterEqual(s['ci95_high_pp'],s['difference_pp']);self.assertTrue(0<=s['two_sided_p_value']<=1)
    def test_numeric_contract(self):
        spec={'type':'int','sql':'INT UNSIGNED','nullable':False}
        validate_value('44.0',spec)
        with self.assertRaises(ValueError):validate_value('44.5',spec)
        with self.assertRaises(ValueError):validate_value('',spec)
    def test_dashboard_data(self):
        js=(ROOT/'docs/data/dashboard-data.js').read_text()
        payload=json.loads(js.removeprefix('window.BHARATCART_DATA = ').strip().removesuffix(';'))
        self.assertEqual(payload,self.snapshot)
    def test_pbip_fields_layout(self):
        root=ROOT/'powerbi/BharatCart'
        model=json.loads((root/'BharatCart.SemanticModel/model.bim').read_text())['model']
        names={t['name']:{'Column':{c['name'] for c in t['columns']},'Measure':{m['name'] for m in t.get('measures',[])}} for t in model['tables']}
        definition=root/'BharatCart.Report/definition/pages'
        pages=json.loads((definition/'pages.json').read_text())['pageOrder']
        self.assertEqual(len(pages),5)
        for p in pages:
            page=json.loads((definition/p/'page.json').read_text())
            rects=[]
            for f in (definition/p/'visuals').glob('*/visual.json'):
                v=json.loads(f.read_text());pos=v['position'];x,y,w,h=(pos[n] for n in ['x','y','width','height'])
                self.assertLessEqual(x+w,page['width']);self.assertLessEqual(y+h,page['height'])
                for a,b,c,d in rects:self.assertFalse(x<a+c and x+w>a and y<b+d and y+h>b, f'Overlap: {p}')
                rects.append((x,y,w,h))
                for role in v['visual']['query']['queryState'].values():
                    for projection in role['projections']:
                        typ,expr=next(iter(projection['field'].items()))
                        entity=expr['Expression']['SourceRef']['Entity'];self.assertIn(expr['Property'],names[entity][typ])
if __name__=='__main__':unittest.main()
