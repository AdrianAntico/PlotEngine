# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.core import Chart as _engine_Chart
from plotengine.experience import Display as _engine_Display
from plotengine.advanced import Heatmap as _engine_Heatmap
from plotengine.charts import Lines as _engine_Lines
from plotengine.advanced import Sankey as _engine_Sankey
from plotengine.experience import Tabs as _engine_Tabs
from plotengine.design import designs as _engine_designs
from plotengine.core import open_chart as _engine_open_chart
import copy
import polars as pl

from plotengine.display import _page_style,html_document

def test_all_curated_compositions_follow_native_theme_without_changing_charts(tmp_path):
 d=pl.DataFrame({'x':[0.,1.,2.],'y':[-0.,1.0000000000000002,3.]})
 for name in _engine_designs().inspect():
  c=_engine_Lines(data=d,x='x',y='y',theme=name)
  original=copy.deepcopy(c.option)
  world=_engine_Tabs(_engine_Display(c,c),c,titles=['Overview','Detail'])
  html=html_document(world)
  assert '--vi-surface:'+c.option['backgroundColor'] in html
  assert 'var(--vi-accent)' in html and 'prefers-reduced-motion' in html
  assert c.option==original and c.data().equals(d)
  p=tmp_path/(name+'.vi');world.save(p)
  assert _page_style(_engine_open_chart(p))==_page_style(world)

def test_only_validated_appearance_values_enter_css():
 c=_engine_Chart({'backgroundColor':'red;display:none','textStyle':{'fontFamily':'x}</style><script>bad()</script>'},'color':['url(evil)']})
 style=_page_style(c)
 assert 'evil' not in style and 'script' not in style and 'display:none' not in style
 assert '--vi-surface:#ffffff' in style

def test_compact_header_and_quiet_grid_preserve_native_precedence():
 d=pl.DataFrame({'x':[0.,1.],'y':[1.,2.]})
 c=_engine_Lines(data=d,x='x',y='y',theme='nocturne')
 # Nocturne places the toolbox at 74. Python does not add the R provenance subtitle.
 assert (c.option.get('title') or {}).get('subtext') is None
 assert c.option['toolbox']['top']==74
 assert c.option['toolbox']['itemGap']==12
 assert c.option['xAxis']['splitLine']['show'] is False
 assert c.option['yAxis']['splitLine']['lineStyle']['type']=='solid'
 explicit=_engine_Lines(data=d,x='x',y='y',theme='nocturne',native={'toolbox':{'top':91},'xAxis':{'splitLine':{'show':True}}})
 assert explicit.option['toolbox']['top']==91
 assert explicit.option['xAxis']['splitLine']['show'] is True

def test_heatmap_appearance_preserves_domain_values_and_native_ramp():
 d=pl.DataFrame({'x':['a','b'],'y':['u','v'],'z':[-2.,1.0000000000000002]})
 c=_engine_Heatmap(d,'x','y','z',theme='aurora')
 assert c.option['visualMap']['min']==-2. and c.option['visualMap']['max']==1.0000000000000002
 assert c.option['visualMap']['inRange']['color'][-1]==_engine_designs().get('aurora')['colors'][0]
 assert c.data().equals(d)
 explicit=_engine_Heatmap(d,'x','y','z',theme='aurora',native={'visualMap':{'inRange':{'color':['#111111','#eeeeee']}}})
 assert explicit.option['visualMap']['inRange']['color']==['#111111','#eeeeee']
 c=_engine_Sankey(pl.DataFrame({'source':['a'],'target':['b'],'value':[42.]}),'source','target','value',theme='aurora')
 assert 'xAxis' not in c.option and 'yAxis' not in c.option
