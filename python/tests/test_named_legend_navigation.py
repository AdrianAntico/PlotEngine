# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Lines as _engine_Lines
from plotengine.core import open_chart as _engine_open_chart

import polars as pl
import pytest

def data():
 return pl.DataFrame({'x':range(120),'a':[-0.,1.0000000000000002]+[float(i%17)for i in range(118)],'b':[float(i%11)for i in range(120)]})

@pytest.mark.parametrize('position',['bottom','left','right','top'])
@pytest.mark.parametrize('creation',[False,True])
def test_named_navigation_survives_reopen(tmp_path,position,creation):
 d=data();base=_engine_Lines(data=d,x='x',y=['a','b'],theme='nocturne')
 c=_engine_Lines(data=d,x='x',y=['a','b'],theme='nocturne',legend=position) if creation else base._customize(legend=position)
 if position=='bottom':
  assert c.option['legend']['bottom']==50
 else:
  assert c.option['legend'].get(position)==0
 for q in [c]:
  for branch in q.option['media']:
   zs=branch['option'].get('dataZoom',[])
   if any(z.get('id')=='vi-adaptive-slider'for z in zs):
    l={**q.option['legend'],**branch['option'].get('legend',{})};active=any(z.get('show')for z in zs if z['type']=='slider')
    assert l[position]==(50 if position=='bottom' and active else 0)
    assert l['orient']==('vertical'if position in ('left','right')else'horizontal')
    if position in ('left','right'):assert l['top']=='middle' and l['bottom'] is None
    elif position=='top':assert l['bottom'] is None
    else:assert l['top'] in (None,'auto')
 c.save(tmp_path/'chart.vi');r=_engine_open_chart(tmp_path/'chart.vi')
 assert r.data().equals(d) and base.data().equals(d)
 for branch in r.option['media']:
  zs=branch['option'].get('dataZoom',[])
  if any(z.get('id')=='vi-adaptive-slider'for z in zs):
   # Constructors need only reserve bottom placement; no automatic branch may contradict named top/side intent.
   l=branch['option'].get('legend',{})
   if position=='bottom':assert l['bottom']==(50 if any(z.get('show')for z in zs if z['type']=='slider')else 0)
   else:assert not l or l.get(position)==0

def test_authored_media_and_legend_keep_priority():
 d=data();media=[{'query':{'maxWidth':500},'option':{'legend':{'bottom':7,'top':'auto'}}}]
 c=_engine_Lines(data=d,x='x',y=['a','b'],native={'media':media})
 assert c._customize(legend='left').option['media']==media
 c=_engine_Lines(data=d,x='x',y=['a','b'],native={'legend':{'bottom':7,'top':'auto'}})
 assert c._customize(legend='bottom').option['legend']['bottom']==7
