import math
import polars as pl
import pytest
import visualization_intelligence as vi

def data():return pl.DataFrame({'month':['Jan','Feb','Mar'],'revenue':[-0.,58.,84.00000000000001],'plan':[48.,54.,78.]})
def chart(theme='nocturne',**kw):return vi.Bars(data=data(),x='month',y='revenue',theme=theme,layers=[vi.layer('plan',name='Plan',line_width=6,line_type='dashed',symbol_size=10)],**kw)

def test_theme_value_portable_and_detached(tmp_path):
 t=vi.theme('research',extends='nocturne',colors=['#FFB454','#67D4BF'],font_size=15)
 original=t.inspect();copy=t.inspect();copy['settings']['font_size']=72
 assert t.inspect()==original
 with pytest.raises(AttributeError):t.name='changed'
 t.save(tmp_path/'research.json');loaded=vi.theme(tmp_path/'research.json')
 assert loaded.inspect()==t.inspect()
 with pytest.raises(vi.VIError,match='VI_SAVE'):t.save(tmp_path/'research.json')
 for value in (t,loaded,str(tmp_path/'research.json')):
  c=chart(value);assert c.option['textStyle']['fontSize']==15
  c.save(tmp_path/(str(id(value))+'.vi'));o=vi.open_chart(tmp_path/(str(id(value))+'.vi'));assert o.option==c.option
  assert o.data('data').equals(data())
 with pytest.raises(vi.VIError,match='VI_DESIGN'):vi.theme('research')
 with pytest.raises(vi.VIError,match='VI_THEME'):vi.theme(t,colors=['#ffffff'])

@pytest.mark.parametrize('constructor',[vi.Bars,vi.Lines,vi.Areas,vi.Points])
def test_aliases_keep_canonical_spec(constructor):
 a=constructor(data=data(),x='month',y='revenue',theme='nocturne');b=constructor(data(),'month','revenue',design='nocturne')
 assert a.option==b.option and a.to_spec()==b.to_spec()
 with pytest.raises(vi.VIError,match='VI_ARGUMENT'):constructor(data(),data=data(),x='month',y='revenue')
 with pytest.raises(vi.VIError,match='VI_THEME'):constructor(data=data(),x='month',y='revenue',theme='nocturne',design='studio')

def test_targeted_edit_replay_identity_and_native(tmp_path):
 c=chart();before=c.option
 q=c.customize(series='Plan',line_width=4,line_type='dotted',symbol_size=7,title='Revised')
 assert q.option['series'][0]==before['series'][0]
 assert q.option['series'][1]['lineStyle']=={**before['series'][1]['lineStyle'], 'width':4, 'type':'dotted'}
 assert q.option['series'][1]['id']==before['series'][1]['id']
 q.save(tmp_path/'q.vi');o=vi.open_chart(tmp_path/'q.vi');assert o.option==q.option
 r=o.update(data());assert r.option==o.option
 assert math.copysign(1,r.data('data')['revenue'][0])==-1
 assert r.data('data')['revenue'][-1]==84.00000000000001
 assert c.option==before
 for name in ('missing','revenue'):
  with pytest.raises(vi.VIError):c.customize(series=name,line_width=4)
 with pytest.raises(vi.VIError,match='VI_SERIES'):vi.Chart({'series':[{'name':'same','type':'line'},{'name':'same','type':'line'}]}).customize(series='same',line_width=4)
 assert c.customize(series=before['series'][1]['id'],line_width=3).option['series'][1]['lineStyle']['width']==3
 native=chart(native={'series':[{'name':'Plan','lineStyle':{'width':9}}]})
 assert native.option['series'][1]['lineStyle']['width']==9
 assert native.customize(series='Plan',line_width=4).option['series'][1]['lineStyle']['width']==4

@pytest.mark.parametrize('kw',[{'line_width':-1},{'line_width':True},{'line_type':'spline'},{'symbol_size':float('inf')},{'opacity':2},{'show_symbol':1}])
def test_layer_refusals(kw):
 with pytest.raises(vi.VIError,match='VI_LAYER'):vi.layer('plan',**kw)

def test_layer_native_precedence():
 c=vi.Bars(data=data(),x='month',y='revenue',layers=[vi.layer('plan',line_width=6,line_type='dashed',native={'lineStyle':{'width':8}})])
 baseline=vi.Bars(data=data(),x='month',y='revenue',layers=[vi.layer('plan',line_width=6,line_type='dashed')])
 assert c.option['series'][1]['lineStyle']=={**baseline.option['series'][1]['lineStyle'], 'width':8}

def test_named_group_target_survives_changed_input_group_order(tmp_path):
 d=pl.concat([data().with_columns(pl.lit(g).alias('cohort')) for g in ('A','B')])
 c=vi.Lines(data=d,x='month',y='revenue',group='cohort',layers=[vi.layer('plan',line_width=6)])
 q=c.customize(series='B / plan',line_width=4)
 q.save(tmp_path/'group.vi');o=vi.open_chart(tmp_path/'group.vi')
 moved=o.update(d.reverse())
 values={s['name']:s.get('lineStyle',{}).get('width') for s in moved.option['series']}
 assert values['B / plan']==4 and values['A / plan']==6
 assert moved.data('data').equals(d.reverse())

def test_public_theme_discovery_is_callable_guidance():
 row=next(r for r in vi.capabilities('config.theme') if r['id']=='config.theme')
 names={b['python_qualified'] for b in row['python_bindings']}
 assert {'theme','Theme.inspect','Theme.save','Chart.customize','layer'} <= names
 assert 'Create:' in vi.discover()[0]['workflow']
