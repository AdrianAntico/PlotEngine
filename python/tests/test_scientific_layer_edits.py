from concurrent.futures import ThreadPoolExecutor
import math
import polars as pl
import pytest
import visualization_intelligence as vi
from test_live_ordering import command,ack

def world():
 d=pl.DataFrame(dict(t=[0,0,7,7],id=['A','B']*2,x=[-0.,1.+2**-52]*2,density=[1.,2.,3.,4.],cdf=[.1,.2,.3,.4]))
 w=vi.World(d,vi.Lines(d.head(2),'x','density',title='Density'),vi.Points(d.head(2),'x','density',title='Other scientific view'),time='t',keys='id').evolve(index=2)
 return vi.Tabs(vi.Lines(d.head(2),'x','density'),w,titles=['Context','Probability'])

def test_reusable_layer_add_replace_remove_uses_retained_data_and_saved_index(tmp_path):
 w=world();before=w.to_spec();layer=vi.layer('cdf',axis=1,name='Cumulative mass',color='#123456')
 c=w.charts[1].charts[0];c._selection_keys=('node:19:character:character2:VA',)
 edited=w.edit_view(('Probability','Density'),layers=[layer],secondary_label='Cumulative probability')
 assert edited.charts[0]is w.charts[0]and edited.charts[1].charts[1]is w.charts[1].charts[1]
 e=edited.charts[1].charts[0];assert len(e.option['series'])==2 and e.option['series'][1]['yAxisIndex']==1
 assert e.option['yAxis'][1]['name']=='Cumulative probability'and e._frames['index']==2
 assert e._selection_keys==c._selection_keys and e.data().equals(c.data())
 assert math.copysign(1,e.data()['x'][0])==-1 and w.to_spec()==before
 opened=vi.open_chart(edited.save(tmp_path/'layers.vi'));assert opened.to_spec()==edited.to_spec()
 removed=opened.edit_view([1,0],layers=[]);assert len(removed.charts[1].charts[0].option['series'])==1
 assert removed.charts[1].charts[0]._frames['index']==2 and len(opened.charts[1].charts[0].option['series'])==2
 layer['name']='caller changed';assert e.to_spec()['layers'][0]['name']=='Cumulative mass'

def test_changed_prepared_values_and_layers_replace_only_caller_named_values():
 c=world().charts[1].charts[0];d=c.data();changed=d.with_columns(pl.lit(.75).alias('cdf'))
 result=c.update(changed,layers=[vi.layer('cdf',axis=1)])
 assert result.data()['cdf'].to_list()==[.75]*4 and c.data()['cdf'].to_list()==[.1,.2,.3,.4]
 assert result._frames['index']==2 and result.data()['density'].equals(c.data()['density'])

@pytest.mark.parametrize('layers',[None,{},'cdf',[1],[{'y':'cdf','native':{},'options':{}}]])
def test_structurally_invalid_layers_refuse(layers):
 c=world().charts[1].charts[0];old=c.to_spec()
 with pytest.raises(vi.VIError,match='VI_LAYER'):c.update(layers=layers)
 assert c.to_spec()==old

def test_new_layer_callbacks_need_own_authorization_and_admitted_callbacks_survive():
 with vi.configure(trust=True):
  handler=vi.JS('function(p){window.clicked=p.name;}')
  formatter=vi.JS('function(p){return p.name;}')
  chart=vi.Lines(pl.DataFrame(dict(x=[1.],density=[2.],cdf=[.3])),'x','density',on_click=handler)
 malicious=vi.layer('cdf',native={'label':{'formatter':{'javascript':'function(){return 7;}','trust':True}}})
 with pytest.raises(vi.VIError,match='SPEC_CALLBACK'):chart.update(layers=[malicious])
 result=chart.update(layers=[vi.layer('cdf',native={'label':{'formatter':formatter}})])
 assert result._controls['on'][0]['handler'].javascript==handler.javascript
 assert result.option['series'][1]['label']['formatter'].javascript==formatter.javascript
 assert len(result.update(layers=[]).option['series'])==1

@pytest.mark.parametrize('path',[('Probability','Density'),[1,0]])
def test_targeted_display_replacement_sends_one_chart_and_keeps_other_templates(path):
 w=world();edited=w.edit_view(path,layers=[vi.layer('cdf',axis=1)])
 with w.serve()as live,ThreadPoolExecutor(max_workers=1)as pool:
  old=dict(live._templates);call=pool.submit(live.update,edited,view=path)
  cmd=command(live);assert cmd['op']=='chart'and cmd['index']==1 and 'charts'not in cmd
  assert cmd['chart']['frames']['index']==2 and len(cmd['chart']['option']['series'])==2
  ack(live,cmd);call.result(timeout=3)
  assert live._templates[0]is old[0]and live._templates[2]is old[2]
  assert len(live.snapshot().charts[1].charts[0].option['series'])==2

def test_single_supplied_chart_can_replace_nested_target_and_layout_changes_refuse():
 w=world();c=w.charts[1].charts[0].update(layers=[vi.layer('cdf')])
 with w.serve()as live,ThreadPoolExecutor(max_workers=1)as pool:
  call=pool.submit(live.update,c,view=('Probability','Density'));cmd=command(live);assert cmd['index']==1;ack(live,cmd);call.result(timeout=3)
  before=live._sequence
  with pytest.raises(vi.VIError,match='VI_DISPLAY_LAYOUT'):live.update(vi.Display(c),view=('Probability','Density'),timeout=0)
  assert live._sequence==before

@pytest.mark.parametrize('path',[(),True,('Missing',),('Probability',),('Context',0),(1,3)])
def test_invalid_update_paths_refuse_before_admission(path):
 w=world()
 with w.serve()as live:
  with pytest.raises(vi.VIError,match='VI_VIEW'):live.update(w,view=path,timeout=0)
  assert live._sequence==0 and not live._inflight


def test_named_secondary_label_uses_readable_side_placement_without_changing_primary_axis():
 c=vi.Lines(pl.DataFrame(dict(x=[1.,2.],density=[.2,.3],cdf=[.1,.9])),'x','density',layers=[vi.layer('cdf',axis=1)])
 primary=c.option['yAxis'][0];styled=c.customize(secondary_label='Cumulative probability')
 assert styled.option['yAxis'][0]==primary
 axis=styled.option['yAxis'][1]
 assert axis['name']=='Cumulative probability' and axis['nameLocation']=='middle' and axis['nameRotate']==90 and axis['nameGap']==50
 assert styled.data().equals(c.data())

def test_explicit_native_secondary_axis_placement_still_wins():
 c=vi.Lines(pl.DataFrame(dict(x=[1.],density=[.2],cdf=[.5])),'x','density',layers=[vi.layer('cdf',axis=1)],native={'yAxis':[{}, {'nameLocation':'end','nameRotate':0,'nameGap':12}]})
 styled=c.customize(secondary_label='Native controlled')
 axis=styled.option['yAxis'][1]
 assert axis['nameLocation']=='end'and axis['nameRotate']==0 and axis['nameGap']==12
