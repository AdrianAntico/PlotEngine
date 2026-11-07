# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Lines as _engine_Lines
from plotengine.charts import layer as _engine_layer
from plotengine.core import open_chart as _engine_open_chart
import struct
import polars as pl
import pytest


@pytest.mark.parametrize('theme',['studio','nocturne','editorial','aurora','copper','ink'])
@pytest.mark.parametrize('count,expected',[(8,False),(48,False),(49,False),(120,False)])
def test_automatic_marker_density_preserves_all_supplied_points(theme,count,expected,tmp_path):
 d=pl.DataFrame({'x':list(range(count)),'y':[-0.,1.0000000000000002]+[None if i==47 else float(i)for i in range(2,count)]})
 c=_engine_Lines(data=d,x='x',y='y',theme=theme)
 assert c.option['series'][0]['showSymbol'] is expected
 assert c.option['series'][0].get('connectNulls',False) is False
 assert c.data().equals(d)
 c.save(tmp_path/'line.vi');q=_engine_open_chart(tmp_path/'line.vi')
 assert q.option==c.option and q.data().equals(d)
 assert struct.pack('>d',q.data()['y'][0])==struct.pack('>d',-0.)
 assert struct.pack('>d',q.data()['y'][1])==struct.pack('>d',1.0000000000000002)

@pytest.mark.parametrize('flag',[False,True])
def test_explicit_markers_and_named_layers_retain_priority(flag):
 d=pl.DataFrame({'x':list(range(120)),'y':list(range(120)),'z':list(range(120))})
 for c in [_engine_Lines(data=d,x='x',y='y',show_symbol=flag),_engine_Lines(data=d,x='x',y='y',native={'series':[{'showSymbol':flag}]})]:
  assert c.option['series'][0]['showSymbol'] is flag
 q=_engine_Lines(data=d,x='x',y='y',layers=[_engine_layer('z',show_symbol=flag)])
 assert q.option['series'][1]['showSymbol'] is flag
 assert q.option['series'][0]['showSymbol'] is False

def test_endpoint_names_stay_on_short_comparisons_and_yield_to_explicit_choices():
 d=pl.DataFrame({'x':[1,2,3],'a':[1.,2.,3.],'b':[-0.,4.,5.]})
 c=_engine_Lines(data=d,x='x',y=['a','b'],theme='nocturne')
 assert all(s['endLabel']==dict(show=True,formatter='{a}',distance=8) for s in c.option['series'])
 assert c.option['grid']['right']==120
 assert all(s['labelLayout']['moveOverlap']=='shiftY' for s in c.option['series'])
 assert all(s['labelLayout']['hideOverlap'] is False for s in c.option['series'])
 assert c.data().equals(d)
 assert 'endLabel' not in _engine_Lines(data=d,x='x',y='a').option['series'][0]
 quiet=_engine_Lines(data=d,x='x',y=['a','b'],labels=False)
 assert all(s.get('endLabel',{}).get('show') is not True for s in quiet.option['series'])
 native=_engine_Lines(data=d,x='x',y=['a','b'],native={'series':[{'endLabel':{'show':False,'formatter':'{a}'}}]})
 assert native.option['series'][0]['endLabel']['show'] is False
 assert native.option['series'][1]['endLabel']['show'] is True

def test_keyed_selection_and_group_local_density_are_preserved():
 d=pl.DataFrame({'x':list(range(120)),'y':list(range(120))})
 c=_engine_Lines(data=d,x='x',y='y',keys='x',selection_group='shared')
 assert c.option['series'][0]['showSymbol'] is True
 assert c.option['series'][0]['viKeyDimension']
 grouped=pl.DataFrame({'x':list(range(40))*2,'y':list(range(40))*2,'g':['a']*40+['b']*40})
 q=_engine_Lines(data=grouped,x='x',y='y',group='g')
 assert all(s['showSymbol'] is False for s in q.option['series'])
 assert q.data().equals(grouped)
