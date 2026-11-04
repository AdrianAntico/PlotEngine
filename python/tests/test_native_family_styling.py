# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.native_families import Bar3D as _engine_Bar3D
from plotengine.native_families import Calendar as _engine_Calendar
from plotengine.native_families import Radar as _engine_Radar
from plotengine.native_families import Tree as _engine_Tree
from plotengine.core import open_chart as _engine_open_chart
import polars as pl


def test_calendar_paint_preserves_sparse_mapping_and_authored_layout(tmp_path):
 d=pl.DataFrame({'day':['2026-01-02','2026-02-03'],'v':[1.,None]})
 c=_engine_Calendar(d,'day','v');values=c.option['series'][0]['data']
 for name in ['journal','nocturne','aurora']:
  c=c._customize(theme=name)
  assert c.option['series'][0]['data']==values
  assert c.option['calendar']['dayLabel']['color']==c.option['textStyle']['color']
  assert c.option['calendar']['itemStyle']['color']==c.option['backgroundColor']
 p=tmp_path/'calendar.vi';c.save(p);assert _engine_open_chart(p).option['calendar']==c.option['calendar']
 c=_engine_Calendar(d,'day','v',native={'calendar':{'top':177,'dayLabel':{'color':'#abcdef'}}})._customize(theme='journal')
 assert c.option['calendar']['top']==177
 assert c.option['calendar']['dayLabel']['color']=='#abcdef'

def test_native_mark_styles_preserve_coordinates_bounds_and_tree():
 b=_engine_Bar3D(pl.DataFrame({'x':[0.,1.],'y':[0.,1.],'z':[-2.,3.]}),'x','y','z')
 assert b.option['series'][0]['barSize']==8
 assert b.option['series'][0]['data']==[[0.,0.,-2.],[1.,1.,3.]]
 assert b._customize(native={'series':[{'barSize':13}]})._customize(theme='journal').option['series'][0]['barSize']==13
 r=_engine_Radar(pl.DataFrame({'a':[1.],'b':[2.],'c':[3.]}),['a','b','c'],{k:[0,4] for k in ['a','b','c']})
 assert [v['max'] for v in r.option['radar']['indicator']]==[4,4,4]
 assert r.option['radar']['axisName']['color']==r.option['textStyle']['color']
 t=_engine_Tree(pl.DataFrame({'id':['root','child'],'parent':[None,'root'],'v':[None,-3.]}),value='v')
 assert t.option['series'][0]['data'][0]['children'][0]['value']==-3.
 assert t.option['series'][0]['label']['position']=='top'
