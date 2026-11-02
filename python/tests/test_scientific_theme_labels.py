import polars as pl
import visualization_intelligence as vi

def test_ternary_labels_never_default_to_projected_coordinates():
 d=pl.DataFrame({'a':[.7,.2,.1],'b':[.2,.5,.3],'c':[.1,.3,.6]})
 chart=vi.Ternary(d,'a','b','c');data=chart.option['series'][3]['data']
 for theme in ['nocturne','journal','blueprint']:
  chart=chart.customize(theme=theme)
  assert chart.option['series'][3]['label']['show'] is False
  assert chart.option['series'][3]['data']==data
  assert [p['label']['formatter'] for p in chart.option['series'][2]['data']]==['a','b','c']
 own=chart.customize(native={'series':[{}, {}, {}, {'label':{'show':True,'formatter':'Authored'}}]})
 assert own.option['series'][3]['label']['formatter']=='Authored'
 assert own.option['series'][3]['label']['show'] is True

def test_secondary_title_margin_is_responsive_and_authored_native_wins():
 d=pl.DataFrame({'x':[1,2,3],'y':[2,4,3],'z':[200,400,300]})
 c=vi.Lines(d,'x','y',layers=[vi.layer(y='z',axis=1,type='bar')],secondary_label='Volume (L)')
 assert c.option['grid']['right']>=72
 for branch in c.option.get('media',[]):
  if 'grid' in branch['option']:assert branch['option']['grid'].get('right',72)>=72
 own=c.customize(native={'grid':{'right':91}}).customize(theme='journal')
 assert own.option['grid']['right']==91
 for branch in own.option.get('media',[]):
  if 'grid' in branch['option']:assert branch['option']['grid']['right']==91
