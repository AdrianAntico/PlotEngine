# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.core import Chart as _engine_Chart
from plotengine.design import DesignRegistry as _engine_DesignRegistry
from plotengine.experience import Display as _engine_Display
from plotengine.core import JS as _engine_JS
from plotengine.advanced import Network as _engine_Network
from plotengine._data import VIError as _engine_VIError
from plotengine.core import configure as _engine_configure
from plotengine.design import designs as _engine_designs
from plotengine.spec import from_spec as _engine_from_spec
from plotengine.core import open_chart as _engine_open_chart
from plotengine.design import options as _engine_options
from plotengine.spec import spec as _engine_spec
import math
import polars as pl
import pytest


def native():
 return {'title':{'text':'Supplied'},'xAxis':{'type':'category','data':['A','B']},'yAxis':{'type':'value'},'series':[{'id':'supplied','type':'bar','data':[-0.,1.0000000000000002]}]}

@pytest.mark.parametrize('name',['studio','nocturne','editorial','aurora','copper','ink'])
def test_native_curated_theme_save_open(name,tmp_path):
 before=native();c=_engine_Chart(before)._customize(design=name)
 assert c.option['series'][0]['data']==before['series'][0]['data']
 assert math.copysign(1,c.option['series'][0]['data'][0])==-1
 assert c.to_spec()['interactions']['register_theme']['name']==name
 c.save(tmp_path/'native.vi');o=_engine_open_chart(tmp_path/'native.vi')
 assert o.option==c.option and o._controls['registerTheme']==c._controls['registerTheme']
 assert before==native()

def graph():
 reg=_engine_designs().register('research',extends='nocturne',native={'graph':{'lineStyle':{'color':'#00e5ff','width':6},'itemStyle':{'borderColor':'#ffcc00','borderWidth':4}}})
 n=pl.DataFrame({'id':['A','B'],'label':['First','Second'],'x':[0.,1.],'y':[0.,1.]})
 e=pl.DataFrame({'source':['A'],'target':['B'],'value':[1.0000000000000002]})
 return _engine_Network(n,e,id='id',label='label',x='x',y='y',value='value',design='research',registry=reg)

def test_retained_native_theme_survives_spec_archive_and_semantic_override(tmp_path):
 c=graph();s=c.to_spec();s['style']={'interaction':'quiet'}
 o=_engine_from_spec(s,{r:c.data(r)for r in c.data_refs},designs=c._designs)
 assert o.option['animation'] is False and o.option['tooltip']['show'] is False
 assert o._controls['registerTheme']==c._controls['registerTheme']
 o.save(tmp_path/'research.vi');r=_engine_open_chart(tmp_path/'research.vi')
 assert r._controls['registerTheme']==o._controls['registerTheme'] and r.option==o.option
 assert all(r.data(k).equals(c.data(k))for k in c.data_refs)

def test_native_spec_design_and_external_values_preserve_native_precedence(tmp_path):
 d=pl.DataFrame({'x':['A','B'],'y':[-0.,1.0000000000000002]})
 s=_engine_spec('native',design='nocturne',style={'interaction':'quiet'},native={'dataset':{'source':{'data_ref':'rows'}},'xAxis':{'type':'category'},'yAxis':{'type':'value'},'backgroundColor':'#123456','series':[{'type':'bar','encode':{'x':'x','y':'y'},'itemStyle':{'color':'#AA5500'}}]})
 c=_engine_from_spec(s,{'rows':d});assert c.option['backgroundColor']=='#123456'
 assert c.option['tooltip']['show'] is False and c.option['series'][0]['itemStyle']['color']=='#AA5500'
 assert c._controls['theme']=='nocturne' and c.data('rows').equals(d)
 c.save(tmp_path/'ref.vi');o=_engine_open_chart(tmp_path/'ref.vi');assert o.option==c.option and o.data('rows').equals(d)
 with pytest.raises(_engine_VIError,match='VI_DESIGN'):_engine_from_spec(_engine_spec('native',design='not-registered',native=native()))
 with pytest.raises(_engine_VIError,match='SPEC_CALLBACK'):
  _engine_from_spec(_engine_spec('native',design='nocturne',native={'tooltip':{'formatter':{'javascript':'function(){return 1;}'}}}))

def test_mixed_native_retained_composition_themes_and_edits_survive(tmp_path):
 c=_engine_Display(_engine_Chart(native()),graph())._customize(design='aurora')
 c.save(tmp_path/'board.vi');o=_engine_open_chart(tmp_path/'board.vi')
 assert [x.option for x in o.charts]==[x.option for x in c.charts]
 assert all(x._controls['theme']=='aurora'for x in o.charts)
 assert not any(k in c.charts[1].option for k in ('xAxis','yAxis'))
 v=o._edit_view(0,native=_engine_options(**{'title.text':'Edited native view'}))
 assert v.charts[0].option['title']['text']=='Edited native view'
 assert v.charts[1].option==o.charts[1].option

def test_local_registry_names_win_and_curated_fallback_is_immutable():
 registry=_engine_DesignRegistry().register('custom',colors=['#112233'])
 before=registry.to_dict();c=_engine_Chart(native(),designs=registry)._customize(design='nocturne')
 assert c._controls['theme']=='nocturne' and registry.to_dict()==before
 own=_engine_DesignRegistry().register('nocturne',colors=['#AA3300'])
 assert _engine_Chart(native(),designs=own)._customize(design='nocturne').option['color']==['#AA3300']
 with pytest.raises(_engine_VIError,match='VI_DESIGN'):_engine_Chart(native())._customize(design='missing')


def test_native_control_names_use_shared_contract_without_bypassing_callback_trust():
 with _engine_configure(trust=True):
  callback=_engine_JS('function(){return {type:"group",children:[]};}')
 c=_engine_Chart(native(),controls={'registerSeries':[{'name':'fixture','render':callback}]})
 s=c.to_spec();assert 'register_series' in s['interactions'] and 'registerSeries' not in s['interactions']
 with pytest.raises(_engine_VIError,match='SPEC_CALLBACK'):_engine_from_spec(s)
 with _engine_configure(trust=True):o=_engine_from_spec(s)
 assert o._controls['registerSeries'][0]['render'].javascript==callback.javascript
