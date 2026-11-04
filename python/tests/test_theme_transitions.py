# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Lines as _engine_Lines
from plotengine.design import designs as _engine_designs
from plotengine.core import open_chart as _engine_open_chart
from plotengine.design import theme as _engine_theme
import copy,math
import polars as pl


def data():return pl.DataFrame({'x':[1.,2.],'y':[-0.,1.0000000000000002]})

def test_generated_glow_resets_and_returns_through_theme_cycle_and_archive(tmp_path):
 c=_engine_Lines(data=data(),x='x',y='y',title='Supplied signal',theme='aurora')
 before=copy.deepcopy(c.option)
 for name in _engine_designs().inspect():
  q=c._customize(theme=name)
  expected=_engine_designs().inspect(name)['native']['title']['textStyle']['textShadowBlur']
  assert q.option['title']['textStyle']['textShadowBlur']==expected
  assert q.data().equals(c.data()) and math.copysign(1,q.data()['y'][0])==-1
  f=tmp_path/(name+'.vi');q.save(f);r=_engine_open_chart(f)
  assert r.option['title']==q.option['title']
  assert r._customize(theme='aurora').option['title']['textStyle']['textShadowBlur']==_engine_designs().inspect('aurora')['native']['title']['textStyle']['textShadowBlur']
 assert c.option==before

def test_explicit_native_and_inherited_theme_effects_outrank_generated_reset(tmp_path):
 effect=dict(textShadowBlur=6,textShadowColor='#f0aabb',textShadowOffsetX=2,textShadowOffsetY=3)
 c=_engine_Lines(data=data(),x='x',y='y',theme='aurora',native={'title':{'textStyle':effect}})
 q=c._customize(theme='copper');assert all(q.option['title']['textStyle'][k]==v for k,v in effect.items())
 f=tmp_path/'explicit.vi';q.save(f);r=_engine_open_chart(f);assert r.option['title']==q.option['title']
 custom=_engine_theme('glow',extends='copper',native={'title':{'textStyle':effect}})
 assert c._customize(theme=custom).option['title']['textStyle']['textShadowBlur']==6
 assert _engine_Lines(data=data(),x='x',y='y',theme=custom)._customize(theme='studio').option['title']['textStyle']['textShadowBlur']==0
