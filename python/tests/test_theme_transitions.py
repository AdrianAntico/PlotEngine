import copy,math
import polars as pl
import visualization_intelligence as vi

def data():return pl.DataFrame({'x':[1.,2.],'y':[-0.,1.0000000000000002]})

def test_generated_glow_resets_and_returns_through_theme_cycle_and_archive(tmp_path):
 c=vi.Lines(data=data(),x='x',y='y',title='Supplied signal',theme='aurora')
 before=copy.deepcopy(c.option)
 for name in vi.designs().inspect():
  q=c.customize(theme=name)
  expected=vi.designs().inspect(name)['native']['title']['textStyle']['textShadowBlur']
  assert q.option['title']['textStyle']['textShadowBlur']==expected
  assert q.data().equals(c.data()) and math.copysign(1,q.data()['y'][0])==-1
  f=tmp_path/(name+'.vi');q.save(f);r=vi.open_chart(f)
  assert r.option['title']==q.option['title']
  assert r.customize(theme='aurora').option['title']['textStyle']['textShadowBlur']==vi.designs().inspect('aurora')['native']['title']['textStyle']['textShadowBlur']
 assert c.option==before

def test_explicit_native_and_inherited_theme_effects_outrank_generated_reset(tmp_path):
 effect=dict(textShadowBlur=6,textShadowColor='#f0aabb',textShadowOffsetX=2,textShadowOffsetY=3)
 c=vi.Lines(data=data(),x='x',y='y',theme='aurora',native={'title':{'textStyle':effect}})
 q=c.customize(theme='copper');assert all(q.option['title']['textStyle'][k]==v for k,v in effect.items())
 f=tmp_path/'explicit.vi';q.save(f);r=vi.open_chart(f);assert r.option['title']==q.option['title']
 custom=vi.theme('glow',extends='copper',native={'title':{'textStyle':effect}})
 assert c.customize(theme=custom).option['title']['textStyle']['textShadowBlur']==6
 assert vi.Lines(data=data(),x='x',y='y',theme=custom).customize(theme='studio').option['title']['textStyle']['textShadowBlur']==0
