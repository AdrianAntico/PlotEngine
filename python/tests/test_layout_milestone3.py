import struct
import polars as pl
import pytest
import visualization_intelligence as vi
from visualization_intelligence._layout import diagram
from visualization_intelligence.live import _retained_display,_flatten_charts,_layout_signature

def charts():
 d=pl.DataFrame({'id':['a','b','c','d'],'x':[-0.,1.+2**-52,2.,3.],'y':[2.,None,4.,3.],'facet':['A','A','B','B']})
 return d,vi.Lines(data=d,x='x',y='y',title='Signal'),vi.Points(data=d,x='x',y='y',title='Relationship')
def test_named_bento_recipe_archive_and_layout_only_edit(tmp_path):
 d,a,b=charts()
 inner=vi.Display(first=a,second=b,columns=2)
 w=vi.Display(main=a,support=inner,detail=b,layout=['main main support','main main detail'],
  widths=[1,1,1],breakpoints={900:['main support','main detail']})
 assert diagram(w._placement_args['layout'],w.ids)[0]['main']==(1,1,2,2)
 out=w.relayout(layout=['main support detail'],widths=None)
 assert out.charts[0] is a and out.charts[1] is inner
 assert w._placement_args['layout']==['main main support','main main detail']
 edit=w.edit_view(('support','second'),title='Changed')
 assert edit.charts[0] is a and edit.charts[2] is b and edit.charts[1].charts[0] is a
 assert w.charts[1].charts[1].option['title']['text']=='Relationship'
 path=w.save(tmp_path/'board.vi');r=vi.open_chart(path)
 assert r.to_spec()==w.to_spec()
 assert r.inspect()['ids']==['main','support','detail']
 assert [struct.pack('>d',x) for x in r.charts[0].data()['x']]==[struct.pack('>d',x) for x in d['x']]
 html=r.to_html()
 assert '@container' in html and 'data-vi-panel="main"' in html
 assert 'vi-layout-1' in html and 'viContainer1' in html

@pytest.mark.parametrize('kw',[
 {'layout':['main side','main main']},{'layout':['main main']},
 {'layout':['main unknown']},{'layout':['main side','main']},
 {'widths':[1,2]},{'layout':['main side'],'widths':[1]},
 {'layout':['main side'],'widths':[True,1]},{'layout':['main side'],'widths':[1,float('inf')]},
 {'ids':['x','x']},{'ids':['x','<img>']},{'gap':float('nan')},{'row_height':10},
 {'breakpoints':{'900.5':['main side']}},{'breakpoints':{'900':['main main']}},
 {'columns':True},{'columns':0}
])
def test_refuse_invalid_placement_before_data_access(kw):
 _,a,b=charts()
 with pytest.raises((vi.VIError,ValueError),match='VI_LAYOUT|VI_DISPLAY'):
  vi.Display(a,b,ids=['main','side'],**kw) if 'ids' not in kw else vi.Display(a,b,**kw)
def test_caller_isolation_and_live_recipe_reconstruction():
 _,a,b=charts();rows=['a a b'];bp={900:['a b']}
 w=vi.Display(a=a,b=b,layout=rows,breakpoints=bp);rows[0]='invalid';bp[900][0]='invalid'
 assert w._placement_args['layout']==['a a b']
 replacement=b.customize(title='Edited')
 retained=_retained_display(w,[a,replacement])
 assert retained.ids==w.ids and retained._placement_args==w._placement_args
 assert _layout_signature(retained)==_layout_signature(w)
 assert _flatten_charts(retained)[0] is a
 assert _layout_signature(w.relayout(layout=['a b']))!=_layout_signature(w)
def test_free_facets_preserve_supplied_rows_and_bits(tmp_path):
 d,a,_=charts();f=vi.Facet(a,by='facet')
 assert len(f.charts)==2 and [c.data().height for c in f.charts]==[2,2]
 joined=pl.concat([c.data() for c in f.charts])
 assert joined.equals(d)
 r=vi.open_chart(f.save(tmp_path/'facet.vi'))
 assert r.to_spec()==f.to_spec()
 assert struct.pack('>d',r.charts[0].data()['x'][0])==struct.pack('>d',-0.)
def test_layout_does_not_read_observations(monkeypatch):
 _,a,b=charts()
 def no_data(*a,**k):raise AssertionError('layout accessed observations')
 monkeypatch.setattr(a,'data',no_data)
 w=vi.Display(a=a,b=b,layout=['a a b'])
 assert w.relayout(layout=['a b']).charts[0] is a
 assert w.edit_view('b',title='Edited').charts[0] is a

def test_named_layout_live_target_uses_existing_data_free_protocol():
 from concurrent.futures import ThreadPoolExecutor
 from test_live_ordering import command,ack
 _,a,b=charts();w=vi.Display(main=a,support=vi.Display(first=a,second=b))
 with w.serve() as live,ThreadPoolExecutor(max_workers=1) as pool:
  before=dict(live._templates)
  request=pool.submit(live.customize,view=('support','second'),title='Edited')
  packet=command(live)
  assert packet['op']=='style' and packet['index']==2
  assert 'dataset' not in packet and 'charts' not in packet and 'chart' not in packet
  ack(live,packet);request.result(timeout=3)
  assert live._templates[0] is before[0] and live._templates[1] is before[1]
  assert live.snapshot()._placement_args==w._placement_args

def test_aspect_viewport_uses_existing_native_chart_without_axis_edits():
 _,a,b=charts();w=vi.Display(main=a,detail=b,aspects={'detail':1})
 assert w.charts[1] is b and w._placement_args['aspects']=={'detail':1}
 assert 'aspect-ratio:1' in w.to_html()
 with pytest.raises(vi.VIError,match='VI_LAYOUT'):vi.Display(main=a,aspects={'absent':1})
 with pytest.raises(vi.VIError,match='VI_LAYOUT'):vi.Display(main=a,aspects={'main':True})
