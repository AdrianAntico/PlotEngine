# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.charts import layer as _engine_layer
from plotengine.core import open_chart as _engine_open_chart
import polars as pl
import pytest


@pytest.mark.parametrize('horizontal',[False,True])
def test_automatic_labels_follow_native_bar_endpoints_and_keep_tables(horizontal,tmp_path):
 d=pl.DataFrame({'category':['A','B','C'],'v':[-0.,-1.0000000000000002,3.]})
 c=_engine_Bars(data=d,x='category',y='v',horizontal=horizontal)
 assert c.option['series'][0]['label']['position']=='outside'
 assert c.data().equals(d)
 c.save(tmp_path/'bars.vi');q=_engine_open_chart(tmp_path/'bars.vi')
 assert q.option==c.option and q.data().equals(d)

def test_explicit_native_and_layer_positions_keep_priority():
 d=pl.DataFrame({'category':['A','B'],'a':[1,2],'b':[3,4]})
 c=_engine_Bars(data=d,x='category',y='a',native={'series':[{'label':{'position':'inside'}}]})
 assert c.option['series'][0]['label']['position']=='inside'
 q=_engine_Bars(data=d,x='category',y='a',layers=[_engine_layer('b',type='bar',native={'label':{'color':'#ff00ff'}})])
 label=q.option['series'][1]['label']
 assert label['position']=='outside' and label['show'] is True and label['color']=='#ff00ff'
 r=_engine_Bars(data=d,x='category',y='a',layers=[_engine_layer('b',type='bar',native={'label':{'position':'inside','show':False}})])
 assert r.option['series'][1]['label']['position']=='inside'
 assert r.option['series'][1]['label']['show'] is False

def test_mixed_overlay_labels_are_quiet_unless_requested():
 d=pl.DataFrame({'category':['A','B'],'a':[92,78],'goal':[95,84]})
 q=_engine_Bars(data=d,x='category',y='a',layers=[_engine_layer('goal',type='scatter')])
 assert q.option['series'][0]['label']['show'] is False
 assert _engine_Bars(data=d,x='category',y='a').option['series'][0]['label']['show'] is True
 p=_engine_Bars(data=d,x='category',y='a',layers=[_engine_layer('goal',type='scatter')],labels=True)
 assert p.option['series'][0]['label']['show'] is True
