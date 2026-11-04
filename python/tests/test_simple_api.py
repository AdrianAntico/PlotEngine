# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Areas as _engine_Areas
from plotengine.charts import Bars as _engine_Bars
from plotengine.core import Chart as _engine_Chart
from plotengine.charts import Lines as _engine_Lines
from plotengine.charts import Points as _engine_Points
from plotengine._data import VIError as _engine_VIError
from plotengine.discovery import capabilities as _engine_capabilities
from plotengine.discovery import discover as _engine_discover
from plotengine.charts import layer as _engine_layer
from plotengine.core import open_chart as _engine_open_chart
from plotengine.design import theme as _engine_theme
import math
import polars as pl
import pytest


def data():return pl.DataFrame({'month':['Jan','Feb','Mar'],'revenue':[-0.,58.,84.00000000000001],'plan':[48.,54.,78.]})
def chart(theme='nocturne',**kw):return _engine_Bars(data=data(),x='month',y='revenue',theme=theme,layers=[_engine_layer('plan',name='Plan',line_width=6,line_type='dashed',symbol_size=10)],**kw)

def test_theme_value_portable_and_detached(tmp_path):
 t=_engine_theme('research',extends='nocturne',colors=['#FFB454','#67D4BF'],font_size=15)
 original=t.inspect();copy=t.inspect();copy['settings']['font_size']=72
 assert t.inspect()==original
 with pytest.raises(AttributeError):t.name='changed'
 t.save(tmp_path/'research.json');loaded=_engine_theme(tmp_path/'research.json')
 assert loaded.inspect()==t.inspect()
 with pytest.raises(_engine_VIError,match='VI_SAVE'):t.save(tmp_path/'research.json')
 for value in (t,loaded,str(tmp_path/'research.json')):
  c=chart(value);assert c.option['textStyle']['fontSize']==15
  c.save(tmp_path/(str(id(value))+'.vi'));o=_engine_open_chart(tmp_path/(str(id(value))+'.vi'));assert o.option==c.option
  assert o.data('data').equals(data())
 with pytest.raises(_engine_VIError,match='VI_DESIGN'):_engine_theme('research')
 with pytest.raises(_engine_VIError,match='VI_THEME'):_engine_theme(t,colors=['#ffffff'])

@pytest.mark.parametrize('constructor',[_engine_Bars,_engine_Lines,_engine_Areas,_engine_Points])
def test_aliases_keep_canonical_spec(constructor):
 a=constructor(data=data(),x='month',y='revenue',theme='nocturne');b=constructor(data(),'month','revenue',design='nocturne')
 assert a.option==b.option and a.to_spec()==b.to_spec()
 with pytest.raises(_engine_VIError,match='VI_ARGUMENT'):constructor(data(),data=data(),x='month',y='revenue')
 with pytest.raises(_engine_VIError,match='VI_THEME'):constructor(data=data(),x='month',y='revenue',theme='nocturne',design='studio')

def test_targeted_edit_replay_identity_and_native(tmp_path):
 c=chart();before=c.option
 q=c._customize(series='Plan',line_width=4,line_type='dotted',symbol_size=7,title='Revised')
 assert q.option['series'][0]==before['series'][0]
 assert q.option['series'][1]['lineStyle']=={**before['series'][1]['lineStyle'], 'width':4, 'type':'dotted'}
 assert q.option['series'][1]['id']==before['series'][1]['id']
 q.save(tmp_path/'q.vi');o=_engine_open_chart(tmp_path/'q.vi');assert o.option==q.option
 r=o._replace_data(data());assert r.option==o.option
 assert math.copysign(1,r.data('data')['revenue'][0])==-1
 assert r.data('data')['revenue'][-1]==84.00000000000001
 assert c.option==before
 for name in ('missing','revenue'):
  with pytest.raises(_engine_VIError):c._customize(series=name,line_width=4)
 with pytest.raises(_engine_VIError,match='VI_SERIES'):_engine_Chart({'series':[{'name':'same','type':'line'},{'name':'same','type':'line'}]})._customize(series='same',line_width=4)
 assert c._customize(series=before['series'][1]['id'],line_width=3).option['series'][1]['lineStyle']['width']==3
 native=chart(native={'series':[{'name':'Plan','lineStyle':{'width':9}}]})
 assert native.option['series'][1]['lineStyle']['width']==9
 assert native._customize(series='Plan',line_width=4).option['series'][1]['lineStyle']['width']==4

@pytest.mark.parametrize('kw',[{'line_width':-1},{'line_width':True},{'line_type':'spline'},{'symbol_size':float('inf')},{'opacity':2},{'show_symbol':1}])
def test_layer_refusals(kw):
 with pytest.raises(_engine_VIError,match='VI_LAYER'):_engine_layer('plan',**kw)

def test_layer_native_precedence():
 c=_engine_Bars(data=data(),x='month',y='revenue',layers=[_engine_layer('plan',line_width=6,line_type='dashed',native={'lineStyle':{'width':8}})])
 baseline=_engine_Bars(data=data(),x='month',y='revenue',layers=[_engine_layer('plan',line_width=6,line_type='dashed')])
 assert c.option['series'][1]['lineStyle']=={**baseline.option['series'][1]['lineStyle'], 'width':8}

def test_named_group_target_survives_changed_input_group_order(tmp_path):
 d=pl.concat([data().with_columns(pl.lit(g).alias('cohort')) for g in ('A','B')])
 c=_engine_Lines(data=d,x='month',y='revenue',group='cohort',layers=[_engine_layer('plan',line_width=6)])
 q=c._customize(series='B / plan',line_width=4)
 q.save(tmp_path/'group.vi');o=_engine_open_chart(tmp_path/'group.vi')
 moved=o._replace_data(d.reverse())
 values={s['name']:s.get('lineStyle',{}).get('width') for s in moved.option['series']}
 assert values['B / plan']==4 and values['A / plan']==6
 assert moved.data('data').equals(d.reverse())

def test_public_theme_discovery_is_callable_guidance():
 row=next(r for r in _engine_capabilities('config.theme') if r['id']=='config.theme')
 names={b['python_qualified'] for b in row['python_bindings']}
 assert {'theme','Theme.inspect','Theme.save','Chart.customize','layer'} <= names
 assert 'Create:' in _engine_discover()[0]['workflow']
