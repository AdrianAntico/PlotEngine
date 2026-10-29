from html.parser import HTMLParser
from collections import Counter
from zipfile import ZipFile
import json,math
import polars as pl
import pytest
import visualization_intelligence as vi

class Markup(HTMLParser):
    def __init__(self):super().__init__();self.nodes=[];self.payload=[];self.in_payload=False
    def handle_starttag(self,tag,attrs):
        a=dict(attrs);self.nodes.append(a)
        if a.get('id')=='vi-python-data':self.in_payload=True
    def handle_data(self,data):
        if self.in_payload:self.payload.append(data)
    def handle_endtag(self,tag):
        if tag=='script':self.in_payload=False

@pytest.mark.parametrize('layout',range(4))
def test_nested_compositions_have_unique_resolvable_navigation_and_stable_payloads(layout,tmp_path):
    d=pl.DataFrame(dict(id=['A','B'],x=[-0.,1.+2**-52],y=[2.,3.]))
    a=vi.Points(d,'x','y',title='A');b=a.customize(title='B');c=a.customize(title='C')
    builders=[lambda:vi.Tabs(a,vi.Tabs(b,c)),lambda:vi.Tabs(vi.Tabs(a,b),c),lambda:vi.Tabs(a,vi.Tabs(b,vi.Tabs(a,c))),lambda:vi.Sections(vi.Display(a,vi.Tabs(b,c)),vi.Tabs(c,a))]
    chart=builders[layout]();path=chart.export(tmp_path/'display.html');m=Markup();m.feed(path.read_text(encoding="utf8"))
    counts=Counter(n['id']for n in m.nodes if 'id'in n);assert all(v==1 for v in counts.values())
    ids={n['id']:n for n in m.nodes if 'id'in n};tabs=[n for n in m.nodes if n.get('role')=='tab'];panels=[n for n in m.nodes if n.get('role')=='tabpanel']
    assert tabs and len(tabs)==len(panels)
    for tab in tabs:
        panel=ids[tab['aria-controls']];assert panel['role']=='tabpanel';assert panel['aria-labelledby']==tab['id']
    payload=json.loads(''.join(m.payload));assert [v['id']for v in payload['charts']]==[f'vi-python-{i}'for i in range(len(payload['charts']))]
    assert all(v['value']['option']['dataset'][0]['source']['x']==[-0.,1.+2**-52]for v in payload['charts'])
    assert all(math.copysign(1,v["value"]["option"]["dataset"][0]["source"]["x"][0])==-1 for v in payload["charts"])
    original=chart.to_spec();reopened=vi.open_chart(chart.save(tmp_path/'display.vi'));assert reopened.to_spec()==original
    edited=reopened.edit_view(0,title='Changed');assert chart.to_spec()==original
    assert d['x'].to_list()==[-0.,1.+2**-52]
