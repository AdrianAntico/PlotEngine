import polars as pl
import visualization_intelligence as vi

def supplied():return pl.DataFrame({'t':[0,1,2],'id':['a']*3,'x':[-0.,.25,.5],'y':[1.0000000000000002,.2,.4],'note':['Exact {c}',None,'Return'],'nx':[-0.,None,.5],'ny':[1.0000000000000002,None,.4]})

def test_six_annotation_identities_rewind_and_archive_without_changing_science(tmp_path):
 d=supplied()
 for name in vi.designs().inspect():
  c=vi.Points(d,'x','y',theme=name).evolve(time='t',keys='id',guide={'point':['nx','ny','note']})
  p=c.option['series'][0]['markPoint']['data'][-1];t=c.option['tooltip']
  assert p['label']['backgroundColor']==t['backgroundColor']
  assert p['label']['color']==t['textStyle']['color']
  assert p['itemStyle']['color']==t['borderColor']
  assert p['name']=='Exact {c}' and p['coord']==[-0.,1.0000000000000002]
  assert 'markPoint'not in c.evolve(index=2).option['series'][0]
  f=tmp_path/(name+'.vi');c.save(f);r=vi.open_chart(f)
  assert r.option['series'][0]['markPoint']==c.option['series'][0]['markPoint']
  assert r.data().equals(d)

def test_authored_callout_style_and_literal_text_still_win():
 d=supplied();native={'series':[{'markPoint':{'label':{'color':'#123456','backgroundColor':'#fff4cc','borderColor':'#667788','fontFamily':'Georgia'},'itemStyle':{'color':'#abcdef'}}}]}
 c=vi.Points(d,'x','y',theme='nocturne',native=native).evolve(time='t',keys='id',guide={'point':['nx','ny','note']})
 p=c.option['series'][0]['markPoint']['data'][-1]
 for k,v in native['series'][0]['markPoint']['label'].items():assert p['label'][k]==v
 assert p['itemStyle']['color']=='#abcdef'and p['label']['formatter']=='{b}'
