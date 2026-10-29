import math
import polars as pl
import pytest
import visualization_intelligence as vi

def native():
 return {'title':{'text':'Supplied'},'xAxis':{'type':'category','data':['A','B']},'yAxis':{'type':'value'},'series':[{'id':'supplied','type':'bar','data':[-0.,1.0000000000000002]}]}

@pytest.mark.parametrize('name',['studio','nocturne','editorial','aurora','copper','ink'])
def test_native_curated_theme_save_open(name,tmp_path):
 before=native();c=vi.Chart(before).customize(design=name)
 assert c.option['series'][0]['data']==before['series'][0]['data']
 assert math.copysign(1,c.option['series'][0]['data'][0])==-1
 assert c.to_spec()['interactions']['register_theme']['name']==name
 c.save(tmp_path/'native.vi');o=vi.open_chart(tmp_path/'native.vi')
 assert o.option==c.option and o._controls['registerTheme']==c._controls['registerTheme']
 assert before==native()

def graph():
 reg=vi.designs().register('research',extends='nocturne',native={'graph':{'lineStyle':{'color':'#00e5ff','width':6},'itemStyle':{'borderColor':'#ffcc00','borderWidth':4}}})
 n=pl.DataFrame({'id':['A','B'],'label':['First','Second'],'x':[0.,1.],'y':[0.,1.]})
 e=pl.DataFrame({'source':['A'],'target':['B'],'value':[1.0000000000000002]})
 return vi.Scene(n,e,id='id',label='label',x='x',y='y',value='value',design='research',registry=reg)

def test_retained_native_theme_survives_spec_archive_and_semantic_override(tmp_path):
 c=graph();s=c.to_spec();s['style']={'interaction':'quiet'}
 o=vi.from_spec(s,{r:c.data(r)for r in c.data_refs},designs=c._designs)
 assert o.option['animation'] is False and o.option['tooltip']['show'] is False
 assert o._controls['registerTheme']==c._controls['registerTheme']
 o.save(tmp_path/'research.vi');r=vi.open_chart(tmp_path/'research.vi')
 assert r._controls['registerTheme']==o._controls['registerTheme'] and r.option==o.option
 assert all(r.data(k).equals(c.data(k))for k in c.data_refs)

def test_native_spec_design_and_external_values_preserve_native_precedence(tmp_path):
 d=pl.DataFrame({'x':['A','B'],'y':[-0.,1.0000000000000002]})
 s=vi.spec('native',design='nocturne',style={'interaction':'quiet'},native={'dataset':{'source':{'data_ref':'rows'}},'xAxis':{'type':'category'},'yAxis':{'type':'value'},'backgroundColor':'#123456','series':[{'type':'bar','encode':{'x':'x','y':'y'},'itemStyle':{'color':'#AA5500'}}]})
 c=vi.from_spec(s,{'rows':d});assert c.option['backgroundColor']=='#123456'
 assert c.option['tooltip']['show'] is False and c.option['series'][0]['itemStyle']['color']=='#AA5500'
 assert c._controls['theme']=='nocturne' and c.data('rows').equals(d)
 c.save(tmp_path/'ref.vi');o=vi.open_chart(tmp_path/'ref.vi');assert o.option==c.option and o.data('rows').equals(d)
 with pytest.raises(vi.VIError,match='VI_DESIGN'):vi.from_spec(vi.spec('native',design='not-registered',native=native()))
 with pytest.raises(vi.VIError,match='SPEC_CALLBACK'):
  vi.from_spec(vi.spec('native',design='nocturne',native={'tooltip':{'formatter':{'javascript':'function(){return 1;}'}}}))

def test_mixed_native_retained_composition_themes_and_edits_survive(tmp_path):
 c=vi.Display(vi.Chart(native()),graph()).customize(design='aurora')
 c.save(tmp_path/'board.vi');o=vi.open_chart(tmp_path/'board.vi')
 assert [x.option for x in o.charts]==[x.option for x in c.charts]
 assert all(x._controls['theme']=='aurora'for x in o.charts)
 assert not any(k in c.charts[1].option for k in ('xAxis','yAxis'))
 v=o.edit_view(0,native=vi.options(**{'title.text':'Edited native view'}))
 assert v.charts[0].option['title']['text']=='Edited native view'
 assert v.charts[1].option==o.charts[1].option

def test_local_registry_names_win_and_curated_fallback_is_immutable():
 registry=vi.DesignRegistry().register('custom',colors=['#112233'])
 before=registry.to_dict();c=vi.Chart(native(),designs=registry).customize(design='nocturne')
 assert c._controls['theme']=='nocturne' and registry.to_dict()==before
 own=vi.DesignRegistry().register('nocturne',colors=['#AA3300'])
 assert vi.Chart(native(),designs=own).customize(design='nocturne').option['color']==['#AA3300']
 with pytest.raises(vi.VIError,match='VI_DESIGN'):vi.Chart(native()).customize(design='missing')


def test_native_control_names_use_shared_contract_without_bypassing_callback_trust():
 with vi.configure(trust=True):
  callback=vi.JS('function(){return {type:"group",children:[]};}')
 c=vi.Chart(native(),controls={'registerSeries':[{'name':'fixture','render':callback}]})
 s=c.to_spec();assert 'register_series' in s['interactions'] and 'registerSeries' not in s['interactions']
 with pytest.raises(vi.VIError,match='SPEC_CALLBACK'):vi.from_spec(s)
 with vi.configure(trust=True):o=vi.from_spec(s)
 assert o._controls['registerSeries'][0]['render'].javascript==callback.javascript
