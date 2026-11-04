# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.core import Chart as _engine_Chart
from plotengine.advanced import Heatmap as _engine_Heatmap
from plotengine.core import open_chart as _engine_open_chart
import copy,math
import polars as pl


def fixture():return pl.DataFrame({'x':['a','b'],'y':['u','v'],'z':[-0.,1.0000000000000002]})

def test_theme_and_palette_repaint_generated_scale_and_preserve_domain(tmp_path):
 d=fixture();c=_engine_Heatmap(d,'x','y','z',theme='aurora');before=copy.deepcopy(c.option)
 for setting,color in [({'theme':'copper'},'#EAA76C'),({'palette':['#ffb454','#452c63']},'#452c63')]:
  q=c._customize(**setting)
  assert q.option['visualMap']['inRange']['color'][-1]==color
  assert q.option['visualMap']['min']==0 and math.copysign(1,q.option['visualMap']['min'])==-1
  assert q.option['visualMap']['max']==1.0000000000000002 and q.data().equals(d)
  f=tmp_path/(color[1:]+'.vi');q.save(f);r=_engine_open_chart(f)
  assert r.option['visualMap']==q.option['visualMap'] and r.data().equals(d)
  assert r.option['series']==q.option['series']
 assert c.option==before

def test_explicit_native_scale_remains_higher_priority_and_raw_chart_is_not_reinterpreted():
 ramp=['#112233','#ddeeff'];c=_engine_Heatmap(fixture(),'x','y','z',theme='aurora',native={'visualMap':{'inRange':{'color':ramp}}})
 assert c._customize(theme='copper').option['visualMap']['inRange']['color']==ramp
 assert c._customize(palette=['#ffb454']).option['visualMap']['inRange']['color']==ramp
 raw=_engine_Chart({'visualMap':{'min':-1,'max':2,'inRange':{'color':ramp}},'series':[{'type':'heatmap','data':[[0,0,1]]}]})
 assert raw._customize(palette=['#ffb454']).option['visualMap']==raw.option['visualMap']
