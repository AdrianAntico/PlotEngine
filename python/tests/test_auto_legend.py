import visualization_intelligence as vi
import polars as pl
import pytest

@pytest.mark.parametrize('manual',['left','right','top','bottom','none'])
@pytest.mark.parametrize('count',[1,2])
def test_auto_restores_existing_design_without_rebuilding(tmp_path,manual,count):
 d=pl.DataFrame({'x':range(120),'a':[-0.,1.0000000000000002]+[float(i%17)for i in range(118)],'b':[float(i%11)for i in range(120)]})
 c=vi.Lines(data=d,x='x',y=['a','b'][:count],theme='nocturne')
 edited=c.customize(legend=manual);q=edited.customize(legend='auto')
 assert q.option['legend']['left']=='center' and q.option['legend']['orient']=='horizontal'
 assert q.option['legend']['show']==(count>1)
 assert q.option['legend']['bottom']==c.option['legend']['bottom']
 assert q.option['series']==c.option['series'] and q.option['dataset']==c.option['dataset']
 assert q._datasets is edited._datasets
 for a,b in zip(c.option.get('media',[]),q.option.get('media',[])):
  for k in ('left','right','top','bottom'):
   expected={**c.option['legend'],**a['option'].get('legend',{})}.get(k)
   actual={**q.option['legend'],**b['option'].get('legend',{})}.get(k)
   assert actual==expected
 q.save(tmp_path/'auto.vi');r=vi.open_chart(tmp_path/'auto.vi')
 for k in ('show','left','right','top','bottom','orient'):assert r.option['legend'].get(k,'horizontal'if k=='orient'else None)==q.option['legend'].get(k)
 assert r.data().equals(d)

def test_auto_preserves_authored_native_priority():
 d=pl.DataFrame({'x':[1,2],'y':[2.,3.]});media=[{'query':{'maxWidth':500},'option':{'legend':{'left':17}}}]
 c=vi.Lines(data=d,x='x',y='y',native={'legend':{'left':33,'top':88},'media':media})
 q=c.customize(legend='left').customize(legend='auto')
 assert q.option['legend']['left']==33 and q.option['legend']['top']==88
 assert q.option['media']==media
