# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Areas as _engine_Areas
from plotengine.charts import Bars as _engine_Bars
from plotengine.advanced import Boxes as _engine_Boxes
from plotengine.core import Chart as _engine_Chart
from plotengine.design import DesignRegistry as _engine_DesignRegistry
from plotengine.advanced import Diagnostics as _engine_Diagnostics
from plotengine.experience import Display as _engine_Display
from plotengine.experience import Evolution as _engine_Evolution
from plotengine.advanced import Forest as _engine_Forest
from plotengine.core import JS as _engine_JS
from plotengine.charts import Lines as _engine_Lines
from plotengine.advanced import Path3D as _engine_Path3D
from plotengine.charts import Points as _engine_Points
from plotengine.advanced import Points3D as _engine_Points3D
from plotengine.advanced import Network as _engine_Network
from plotengine.experience import Sections as _engine_Sections
from plotengine.advanced import Surface3D as _engine_Surface3D
from plotengine.experience import Tabs as _engine_Tabs
from plotengine._data import VIError as _engine_VIError
from plotengine.advanced import Vectors3D as _engine_Vectors3D
from plotengine.discovery import capabilities as _engine_capabilities
from plotengine.core import configure as _engine_configure
from plotengine.design import design as _engine_design
from plotengine.spec import from_spec as _engine_from_spec
from plotengine.charts import layer as _engine_layer
from plotengine._data import materialize as _engine_materialize
from plotengine.spec import modify_spec as _engine_modify_spec
from plotengine.core import open_chart as _engine_open_chart
from plotengine.discovery import shared_assets as _engine_shared_assets
from plotengine.spec import spec as _engine_spec
import inspect,json,math
from decimal import Decimal
from datetime import datetime,timezone
import polars as pl
import pytest

from plotengine._data import identity

@pytest.fixture
def df():return pl.DataFrame({'quarter':['Q1','Q2','Q3'],'actual':[1.,1.+2**-52,-0.0],'planned':[2.,3.,None],'id':['a','b','c']})

@pytest.mark.parametrize('constructor,kind',[(_engine_Bars,'bar'),(_engine_Lines,'line'),(_engine_Areas,'line'),(_engine_Points,'scatter')])
def test_direct_columns_and_isolation(df,constructor,kind):
    before=df.clone();c=constructor(df,'quarter',['actual','planned']);assert c.option['series'][0]['type']==kind
    source=c.option['dataset'][0]['source'];assert isinstance(source,dict);assert source['actual'][1]==1.+2**-52
    assert math.copysign(1,source['actual'][2])==-1;assert source['planned'][-1] is None
    assert df.equals(before);c.option['dataset'][0]['source']['actual'][0]=999;assert c.option['dataset'][0]['source']['actual'][0]==1


def test_named_signature_and_mixed_layers(df):
    params=inspect.signature(_engine_Bars).parameters
    assert {'title','x_label','y_label','padding','font_family','layers','native','on_click'}<=set(params)
    c=_engine_Bars(df,'quarter','actual',layers=[_engine_layer('planned','line',axis=1)],secondary_label='Plan')
    assert [s['type'] for s in c.option['series']]==['bar','line'];assert c.option['series'][1]['yAxisIndex']==1
    assert c.option['yAxis'][1]['name']=='Plan'


def test_group_stack_and_horizontal():
    d=pl.DataFrame({'x':['a','b','a','b'],'g':['one','one','two','two'],'y':[1,2,3,4]})
    c=_engine_Bars(d,'x','y',group='g',stacked=True,horizontal=True)
    assert len(c.option['dataset'])==2;assert all(s['stack']=='total' for s in c.option['series']);assert c.option['yAxis']['type']=='category'


def test_lazy_is_explicit(df):
    with pytest.raises(_engine_VIError,match='VI_LAZY'):_engine_Bars(df.lazy(),'quarter','actual')
    assert _engine_materialize(df.lazy().filter(pl.col('id')=='a')).height==1

@pytest.mark.parametrize('value,code',[(2**53+1,'VI_INTEGER'),(Decimal('0.1'),'VI_DECIMAL')])
def test_refuses_lossy_transport(value,code):
    with pytest.raises(_engine_VIError,match=code):_engine_Bars(pl.DataFrame({'x':['a'],'y':[value]}),'x','y')


@pytest.mark.parametrize('value', [float('nan'), float('inf')])
def test_nonfinite_is_refused_before_render_admission(value):
    frame = pl.DataFrame({'x': ['a'], 'y': [value]})
    with pytest.raises(_engine_VIError, match='VI_NONFINITE'):
        _engine_Bars(frame, 'x', 'y')
    assert math.isnan(frame['y'][0]) if math.isnan(value) else math.isinf(frame['y'][0])


def test_exact_decimal_and_unused_int64():
    c=_engine_Bars(pl.DataFrame({'x':['a'],'y':[Decimal('1.5')],'unused':[2**60]}),'x','y')
    assert c.option['dataset'][0]['source']['y']==[1.5]


def test_pandas_nullable_category_and_caller():
    pd=pytest.importorskip('pandas')
    d=pd.DataFrame({'x':pd.Categorical(['a','b']),'y':pd.array([1,None],dtype='Int64')});before=d.copy(deep=True)
    c=_engine_Bars(d,'x','y');assert c.option['dataset'][0]['source']['y']==[1,None]
    pd.testing.assert_frame_equal(d,before)


def test_dates_zones_nanoseconds_and_ipc(tmp_path):
    d=pl.DataFrame({'x':[1_700_000_000_000_000_001],'y':[1.], 'large':[2**60]}).with_columns(pl.col('x').cast(pl.Datetime('ns','UTC')))
    c=_engine_Bars(d,'x','y');assert '000000001' in c.option['dataset'][0]['source']['x'][0]
    c.save(tmp_path/'nested'/'date.vi');r=_engine_open_chart(tmp_path/'nested'/'date.vi');assert r._datasets['data'].equals(d)
    assert r.option==c.option


def test_style_native_precedence_and_no_data_copy(df,tmp_path):
    c=_engine_Bars(df,'quarter','actual',design=_engine_design(mode='dark',font_family='Georgia'),native={'title':{'text':'Native'}})
    assert c.option['textStyle']['fontFamily']=='Georgia'
    out=c._customize(title='Ignored by explicit native',font_size=20)
    assert out.option['title']['text']=='Native';assert out._option['dataset'] is c._option['dataset']
    out.save(tmp_path/'edited.vi');assert _engine_open_chart(tmp_path/'edited.vi').option==out.option


def test_registry_roundtrip(df,tmp_path):
    reg=_engine_DesignRegistry().register('lab',mode='dark',colors='#3377cc',harmony='analogous')
    reg.export(tmp_path/'design.json');reg2=_engine_DesignRegistry.open(tmp_path/'design.json')
    c=_engine_Bars(df,'quarter','actual',design='lab',registry=reg2);c.save(tmp_path/'design.vi')
    assert _engine_open_chart(tmp_path/'design.vi').option==c.option


def test_shared_spec_refs_callbacks_and_modify(df,tmp_path):
    s=_engine_spec('Bars','results',mapping={'XVar':'quarter','YVar':'actual'},args={'title':'Prepared'},layers=[{'y':'planned','type':'line','axis':1,'options':{}}])
    c=_engine_from_spec(s,{'results':df})
    assert 'source' not in json.dumps(c.to_spec());out=_engine_from_spec(_engine_modify_spec(s,args={'title':'Changed'}),{'results':df});assert out.option['title']['text']=='Changed'
    c.save(tmp_path/'s.vi');restored=_engine_open_chart(tmp_path/'s.vi')
    assert restored.to_spec()==c.to_spec()
    assert {k:v for k,v in c.to_spec().items() if k!='args'}=={k:v for k,v in s.items() if k!='args'}
    assert c.to_spec()['args']==dict(s['args'],width='100%',height=460)
    evil='function(p){window.clicked=p.name;}'
    attacked=_engine_spec('Bars','results',mapping={'XVar':'quarter','YVar':'actual'},interactions={'on':[{'event':'click','handler':{'javascript':evil}}]})
    with pytest.raises(_engine_VIError,match='SPEC_CALLBACK'):_engine_from_spec(attacked,{'results':df})
    forged=_engine_spec('native',native={'series':[{'type':'bar','data':[1]}],'tooltip':{'formatter':{'javascript':evil,'trust':'host'}}})
    with pytest.raises(_engine_VIError,match='SPEC_CALLBACK'):_engine_from_spec(forged,{})
    raw=_engine_spec('Bars','results',mapping={'XVar':'quarter','YVar':'actual'},args={'on_click':evil})
    with pytest.raises(_engine_VIError,match='SPEC_CALLBACK'):_engine_from_spec(raw,{'results':df})
    with _engine_configure(trust=True):
        host=_engine_Bars(df,'quarter','actual',on_click=_engine_JS(evil))
    page=host.to_html();assert '"trust":"host"' in page and evil in page and 'eval(' not in page
    assert host.to_spec()['args']['on_click']=={'javascript':evil}
    restored=_engine_from_spec(host.to_spec(),host._datasets,trust_javascript=True)
    assert isinstance(restored._controls['on'][0]['handler'],_engine_JS)
    assert isinstance(host._replace_data(df)._controls['on'][0]['handler'],_engine_JS)
    host.save(tmp_path/'trusted.vi')
    with pytest.raises(_engine_VIError,match='SPEC_CALLBACK'):_engine_open_chart(tmp_path/'trusted.vi')
    assert isinstance(_engine_open_chart(tmp_path/'trusted.vi',trust_javascript=True)._controls['on'][0]['handler'],_engine_JS)

@pytest.mark.parametrize('patch',[{'version':'99'},{'extra':1},{'family':'os.system'},{'mapping':{'XVar':'missing','YVar':'actual'}}])
def test_invalid_specs_refuse(df,patch):
    s=_engine_spec('Bars','d',mapping={'XVar':'quarter','YVar':'actual'});s.update(patch)
    with pytest.raises(_engine_VIError):_engine_from_spec(s,{'d':df})


def test_native_external_refs_and_plain_strings(df):
    s=_engine_spec('native',native={'dataset':{'source':{'data_ref':'d'}},'title':{'text':'function(){bad();}'}})
    c=_engine_from_spec(s,{'d':df});assert c.option['dataset']['source']['quarter']==df['quarter'].to_list()
    assert 'function(){bad();}' in c.to_html()


def test_selection_character_keys(df):
    c=_engine_Bars(df,'quarter','actual',keys='id',selection_group='linked')
    assert c.option['dataset'][0]['source']['.vi_selection_key']==identity(df,['id'])
    assert identity(pl.DataFrame({'id':['a']}),['id'])==['node:19:character:character2:Va']
    numeric=_engine_Bars(df.with_columns(pl.Series('n',[1,2,3],dtype=pl.Int32)),'quarter','actual',keys='n')
    assert numeric.option['dataset'][0]['source']['.vi_selection_key'][0]=='node:15:integer:integer7:V0x1p+0'

@pytest.mark.parametrize('ctor,kind',[(_engine_Surface3D,'surface'),(_engine_Points3D,'scatter3D'),(_engine_Path3D,'line3D')])
def test_supplied_geometry(ctor,kind,tmp_path):
    d=pl.DataFrame({'x':[0.,1.],'y':[0.,1.],'z':[1.+2**-52,-0.]})
    c=ctor(d,'x','y','z');assert c.option['series'][0]['type']==kind;assert c.option['series'][0]['data'][0][2]==1.+2**-52
    c.save(tmp_path/'geo.vi');assert _engine_open_chart(tmp_path/'geo.vi').option==c.option


def test_intervals_do_not_estimate(tmp_path):
    d=pl.DataFrame({'name':['a','b'],'estimate':[2.,3.],'lo':[1.,2.],'hi':[4.,5.]});c=_engine_Forest(d,'name','estimate','lo','hi')
    assert c.option['series'][0]['data']==[[2.,'a',1.,4.],[3.,'b',2.,5.]]
    c.save(tmp_path/'interval.vi');assert _engine_open_chart(tmp_path/'interval.vi').option==c.option


def test_graph_feedback_empty_and_endpoints():
    n=pl.DataFrame({'id':['a','b'],'label':['Input','Review']});e=pl.DataFrame({'source':['a','b','b'],'target':['b','a','b']})
    c=_engine_Network(n,e);assert len(c.option['series'][0]['links'])==3
    assert len(_engine_Network(n.head(0)).option['series'][0]['data'])==0
    with pytest.raises(_engine_VIError,match='VI_RELATIONSHIP'):_engine_Network(n,pl.DataFrame({'source':['bad'],'target':['a']}))


def test_evolution_irregular_scenarios_and_future_styling(tmp_path):
    d=pl.DataFrame({'t':[0,11,0,3],'case':['a','a','b','b'],'id':['n']*4,'value':[1.,2.,3.,4.]})
    c=_engine_Evolution(d,'id','value',time='t',keys='id',scenario='case',type='bar')
    assert c._frames['navigation']['time_labels']==['0','11','0','3']
    styled=c._customize(title='Future',font_size=20);assert styled._frames is c._frames;assert styled._frame_ops
    styled.save(tmp_path/'frames.vi');r=_engine_open_chart(tmp_path/'frames.vi');assert all(f['widget']['option']['title']['text']=='Future' for f in r._frames['frames'])


def test_composition_edit_save_reopen_export(df,tmp_path):
    a=_engine_Bars(df,'quarter','actual');b=_engine_Lines(df,'quarter','planned')
    for ctor in [_engine_Display,_engine_Tabs,_engine_Sections]:
        c=ctor(a,b)._customize(font_size=18);dest=tmp_path/ctor.__name__;c.save(dest/'edit.vi');r=_engine_open_chart(dest/'edit.vi')
        assert len(r.charts)==2;assert all(x.option['textStyle']['fontSize']==18 for x in r.charts)
        assert r.export(dest/'report').exists();assert 'cdn' not in r.to_html().lower().split('<body>')[0][-200:]


def test_design_uses_shared_canvas_tokens(df):
    from plotengine.design import design_option
    dark=design_option(_engine_design(mode='dark',style='scientific'))
    assert dark['backgroundColor']=='#0f172a'
    assert dark['textStyle']['color']=='#f1f5f9'
    assert dark['textStyle']['fontFamily']=='Georgia, serif'
    assert dark['textStyle']['fontSize']==13
    assert dark['tooltip']['backgroundColor']=='#172337'
    assert dark['xAxis']['axisLine']['lineStyle']['color']=='#94a3b8'
    assert dark['xAxis']['splitLine']['lineStyle']=={'color':'#4b6078','type':'solid'}
    light=design_option(_engine_design(mode='light'))
    assert light['backgroundColor']=='#ffffff'
    assert light['textStyle']=={'color':'#14253d','fontFamily':'system-ui, sans-serif','fontSize':13}
    native=design_option(_engine_design(mode='dark',font_family='Courier New',native={'title':{'textStyle':{'color':'#ff00aa'}}}))
    assert native['title']['textStyle']['color']=='#ff00aa'
    assert native['textStyle']['fontFamily']=='Courier New'
    chart=_engine_Bars(df,'quarter','actual',design=_engine_design(mode='dark',style='scientific'))
    assert chart._controls['theme']=='vi-dark'
    assert chart.option['backgroundColor']=='#0f172a'
    assert chart.option['tooltip']['backgroundColor']=='#172337'
    assert chart.option['textStyle']['fontFamily']=='Georgia, serif'
    page=chart.to_html()
    # The chart paper and ink are the shared tokens. Page chrome paints the
    # canvas variable, which is a blend of that paper, not a second literal.
    assert '--vi-surface:#0f172a' in page and '--vi-ink:#f1f5f9' in page
    assert 'background:var(--vi-canvas)' in page and 'color:var(--vi-ink)' in page
    points=_engine_Points3D(pl.DataFrame({'x':[0.],'y':[0.],'z':[1.]}),'x','y','z',design=_engine_design(mode='dark',style='scientific'))
    assert points.option['series'][0]['symbolSize']==18
    assert points.option['xAxis3D']['axisLabel']['color']=='#f1f5f9'
    assert points._controls['theme']=='vi-dark'


def test_asset_provenance_and_discovery():
    import hashlib
    from importlib.resources import files
    m=_engine_shared_assets()
    import re
    assert re.fullmatch('[0-9a-f]{40}',m['source_sha'])
    assert 'vi-layout.js' in m['files'] and 'vi-resize.js' in m['files'] and 'vi-table.js' in m['files'] and len(m['files'])==16
    for n,v in m['files'].items():assert hashlib.sha256(files('plotengine').joinpath('assets/'+n).read_bytes()).hexdigest()==v['sha256']
    rows=_engine_capabilities('bar');assert rows;assert any(r['python_available'] for r in rows)


def test_points3d_and_playback_are_discoverable():
    rows=_engine_capabilities('points3d')
    hit=next(r for r in rows if r['id']=='echarts.scatter3D')
    assert hit['python_available'] and hit['python_constructors']==['Points3D']
    assert hit['python_bindings'][0]['route']=='discovery_constructor'
    signature=hit['python_bindings'][0]['signature']
    assert signature.startswith('(dt:') and 'x:' in signature and 'z:' in signature
    supplied=pl.DataFrame({'x':[0.0,1.0],'y':[0.0,1.0],'z':[1.0,2.0]})
    chart=_engine_from_spec(_engine_spec('echarts.scatter3D','supplied',mapping={'x':'x','y':'y','z':'z'}),{'supplied':supplied})
    assert chart.option['series'][0]['type']=='scatter3D'
    assert chart.option['series'][0]['data']==[[0.0,0.0,1.0],[1.0,1.0,2.0]]
    playback=next(r for r in _engine_capabilities('playback') if r['id']=='interaction.frame_controls')
    assert {b['python'] for b in playback['python_public_bindings']}=={'Pause','Play','Rewind','Seek','Snapshot','Step'}
    assert playback['python_bindings'][0]['python']=='Evolution'
    assert playback['python_bindings'][0]['route']=='direct_call'
    layout=next(r for r in _engine_capabilities() if r['id']=='config.layout')
    assert layout['python_constructors']==['Display','Sections','Tabs']
    with pytest.raises(_engine_VIError, match='SPEC_FAMILY'):
        _engine_from_spec(_engine_spec('interaction.frame_controls','supplied'),{'supplied':supplied})


def test_evolution_native_layers_and_numeric_keys():
    d=pl.DataFrame({'t':[0,11],'id':[1,1],'y':[1.,2.],'z':[3.,4.]})
    c=_engine_Evolution(d,'id','y',time='t',keys='id',type='bar',layers=[_engine_layer('z','line')],native={'animation':False})
    assert c._frames['frames'][1]['widget']['option']['animation'] is False
    assert len(c.option['series'])==2 and c.option['dataset'][0]['source']['.vi_selection_key']


def test_selection_modes_scope_and_reserved_column():
    d=pl.DataFrame({'x':['a','b'],'y':[1.,2.],'id':['same','same'],'.vi_selection_key':['kept','kept']})
    with pytest.raises(_engine_VIError,match='duplicate row'):_engine_Bars(d,'x','y',keys='id')
    c=_engine_Bars(d,'x','y',keys='id',selection_scope='entity',selection='single')
    assert c.option['series'][0]['selectedMode']=='single'
    assert c.option['series'][0]['viKeyDimension']=='.vi_selection_key_'
    assert '.vi_selection_key_' not in d.columns


def test_shared_design_contract_defaults_and_theme(df,tmp_path):
    payload={'contract':'plotengine.designs','version':'1.0','entries':{'shared':{'name':'shared','kind':'theme','version':'1.0','settings':{'mode':'dark','fill':'gradient','labels':'all','interaction':'quiet','font_family':'Georgia'},'native':{'color':['#38bdf8']}}}}
    r=_engine_DesignRegistry(payload);r.export(tmp_path/'shared.json');assert json.loads((tmp_path/'shared.json').read_text())==payload
    c=_engine_Bars(df,'quarter','actual',design='shared',registry=r)
    assert c.option['tooltip']['show'] is False and c.option['series'][0]['label']['show'] is True
    assert c._controls['theme']=='shared';assert c.option['textStyle']['fontFamily']=='Georgia'
    c.save(tmp_path/'theme.vi');assert _engine_open_chart(tmp_path/'theme.vi').option==c.option
    with pytest.raises(_engine_VIError,match='exists'):r.register('shared',mode='light')
    assert r.register('shared',mode='light',replace=True).get('shared')['mode']=='light'


def test_callback_paths_are_explicit_and_dataset_names_are_unrestricted():
    from plotengine.display import chart_payload
    raw={'dataset':{'source':[{'javascript':'window.shouldNotExecute=true'}]},'series':[]}
    assert chart_payload(_engine_Chart(raw))['evals']==[]
    with _engine_configure(trust=True):
        c=_engine_Chart({'tooltip':{'formatter':_engine_JS('function(){return "ok";}')}})
    assert chart_payload(c)['evals']==[['option','tooltip','formatter']]
    d=pl.DataFrame({'constructor':['a','b'],'value':[1,2]})
    assert _engine_Bars(d,'constructor','value').option['dataset'][0]['source']['constructor']==['a','b']


def test_native_unknown_metadata_and_public_iframe():
    c=_engine_Chart({'series':[]});assert c.metadata is None
    assert 'height:700px' in c.iframe(height=700)


def test_frame_time_types_and_live_composition_refusal(df):
    from plotengine.display import chart_payload
    c=_engine_Evolution(pl.DataFrame({'t':[0,11],'id':['a','a'],'y':[1.,2.]}),'id','y',time='t',keys='id',type='bar')
    assert c._frames['frames'][1]['metadata']['frame']['key']['t']==11
    with pytest.raises(_engine_VIError,match='individual chart'):chart_payload(_engine_Display(_engine_Bars(df,'quarter','actual')))


def test_box_summaries_diagnostics_and_numeric_graph_endpoints():
    d=pl.DataFrame({'label':['A'],'lo':[0.],'q1':[1.],'median':[2.],'q3':[3.],'hi':[4.]})
    assert _engine_Boxes(d,'label','lo','q1','median','q3','hi').option['series'][0]['data']==[[0.,1.,2.,3.,4.]]
    assert _engine_Diagnostics(pl.DataFrame({'x':[1.],'y':[2.]}),'x','y').option['series'][0]['type']=='scatter'
    nodes=pl.DataFrame({'id':[10,20],'label':['A','B']});edges=pl.DataFrame({'source':[10],'target':[20],'p':[.7]})
    c=_engine_Network(nodes,edges,value='p');assert c.option['series'][0]['links'][0]['source']=='10';assert c.option['series'][0]['links'][0]['value']==.7


def test_3d_named_axes_and_late_design(df):
    c=_engine_Surface3D(pl.DataFrame({'x':[0.,1.],'y':[0.,1.],'z':[1.,2.]}),'x','y','z')
    c=c._customize(x_label='First',z_label='Height',xlim=(0,2),zlim=(0,3),padding=25,design=_engine_design(mode='dark'))
    o=c.option;assert o['xAxis3D']['name']=='First' and o['zAxis3D']['name']=='Height'
    assert o['xAxis3D']['max']==2 and o['zAxis3D']['max']==3 and o['grid3D']['left']==25
    assert o['zAxis3D']['axisLabel']['color']=='#f1f5f9'


def test_secondary_names_formats_and_tooltip_digits(df,tmp_path):
    c=_engine_Bars(df,'quarter','actual',layers=[_engine_layer('planned',axis=1)],y_label='Primary',secondary_label='Plan',y_formatter='{value} actual',secondary_formatter='{value} planned',tooltip_digits=8)
    o=c.option;assert o['yAxis'][0]['name']=='Primary' and o['yAxis'][1]['name']=='Plan'
    assert o['yAxis'][1]['axisLabel']['formatter']=='{value} planned'
    assert isinstance(o['tooltip']['valueFormatter'],_engine_JS)
    c.save(tmp_path/'axis.vi');assert _engine_open_chart(tmp_path/'axis.vi').option==c.option


def test_surface_uses_echarts_mesh_order_without_mutating_input():
    d=pl.DataFrame({'x':[0.,0.,1.,1.],'y':[0.,1.,0.,1.],'z':[0.,1.+2**-52,-0.,2.]});before=d.clone()
    rows=_engine_Surface3D(d,'x','y','z').option['series'][0]['data']
    assert [(r[0],r[1]) for r in rows]==[(0.,0.),(1.,0.),(0.,1.),(1.,1.)]
    assert rows[2][2]==1.+2**-52 and math.copysign(1,rows[1][2])==-1
    assert d.equals(before)


def test_cartesian_vectors_use_supported_line3d_and_supplied_endpoints():
    d=pl.DataFrame({'x':[0.],'y':[1.],'z':[2.],'xe':[3.],'ye':[4.],'ze':[5.]})
    c=_engine_Vectors3D(d,'x','y','z','xe','ye','ze')
    assert [s['type'] for s in c.option['series']]==['line3D','scatter3D','scatter3D']
    assert c.option['series'][0]['data']==[[0.,1.,2.],[3.,4.,5.]]
    assert c.option['series'][1]['data']==[[3.,4.,5.]]
    assert c.option['series'][2]['data']==[[0.,1.,2.]]


def test_closing_python_session_wakes_pending_callers_and_releases_data(df):
    import time
    from concurrent.futures import ThreadPoolExecutor
    chart=_engine_Bars(df,'quarter','actual');live=chart.serve()
    with ThreadPoolExecutor(max_workers=1) as pool:
        future=pool.submit(live._replace_chart,chart,timeout=30)
        until=time.monotonic()+2
        while live._sequence==0 and time.monotonic()<until:time.sleep(.005)
        live.close()
        with pytest.raises(RuntimeError,match='VI_CLOSED'):future.result(timeout=2)
    assert live.chart is None and not live._acks and not live._thread.is_alive()
    assert live._commands.get_nowait() is None


def test_factor_identity_matches_existing_r_type():
    assert identity(pl.DataFrame({'id':pl.Series(['a'],dtype=pl.Categorical)}),['id'])==['node:14:integer:factor2:Va']


def test_live_style_patch_does_not_include_observations(df):
    from plotengine.core import presentation_patch,dumps
    c=_engine_Bars(df,'quarter','actual');changed=c._customize(font_size=18,labels=True)
    patch=presentation_patch(c._option,changed._option)
    assert 'dataset' not in patch
    assert all('data' not in s and 'encode' not in s for s in patch.get('series',[]))
    # Theme typography now covers explicit axes, legend and tooltip faces.
    # The bounded presentation patch still carries no supplied observations.
    assert len(dumps(patch))<4096


def test_nonuniform_frame_series_style_refuses_unsound_overlay():
    d=pl.DataFrame({'t':[0,0,1],'g':['A','B','A'],'id':['a','b','a'],'y':[1.,2.,3.]})
    # Make an actual label change: small bars now show labels by default.
    c=_engine_Evolution(d,'id','y',time='t',keys='id',type='bar',group='g',labels=False)
    with pytest.raises(_engine_VIError,match='nonuniform'):c._customize(labels=True)
    assert c._customize(font_size=18)._frames is c._frames


def test_nanosecond_frame_order_and_supplied_scenario_order():
    d=pl.DataFrame({'time':[1700000000000000002,1700000000000000001,1700000000000000003],'case':['B','B','A'],'id':['a']*3,'y':[2.,1.,3.]}).with_columns(pl.col('time').cast(pl.Datetime('ns','UTC')))
    c=_engine_Evolution(d,'id','y',time='time',keys='id',scenario='case',type='bar')
    f=c._frames
    assert f['navigation']['scenario_labels']==['case=B','case=A']
    assert '000000001' in f['navigation']['time_labels'][0]
    assert f['frames'][0]['widget']['option']['dataset'][0]['source']['y']==[1.]
    assert '000000001' in f['frames'][0]['metadata']['frame']['key']['time']


def test_decimal_category_does_not_require_lossy_numeric_conversion():
    d=pl.DataFrame({'quarter':[Decimal('0.1'),Decimal('0.2')],'value':[1.,2.]})
    assert _engine_Bars(d,'quarter','value').option['dataset'][0]['source']['quarter']==['0.1','0.2']


def test_explicit_clear_survives_shared_spec_and_editable_reopen(df,tmp_path):
    registry=_engine_DesignRegistry().register('lab',mode='dark',font_family='Georgia')
    c=_engine_Bars(df,'quarter','actual',design='lab',registry=registry)._customize(font_family=None,x_label=None)
    c.save(tmp_path/'cleared.vi');r=_engine_open_chart(tmp_path/'cleared.vi')
    assert r.option['textStyle']['fontFamily'] is None
    assert r.option['xAxis']['name']==''
    assert r._customize(font_family='Arial').option['textStyle']['fontFamily']=='Arial'


def test_python_host_uses_direct_shared_mount_without_htmlwidgets():
    from importlib.resources import files
    host=files('plotengine').joinpath('assets/python-mount.js').read_text(encoding='utf-8')
    assert 'vi.mount(el,x)' in host and 'root.HTMLWidgets=' not in host and 'compileAuthorized' in host and 'Function(' not in host


def test_native_escape_hatch_refuses_unsafe_browser_numbers():
    c=_engine_Chart({'xAxis':{'max':2**53+1},'series':[]})
    with pytest.raises(_engine_VIError,match='VI_INTEGER'):c.to_html()


def test_developer_trust_is_one_context_boolean(df, tmp_path):
    import contextvars
    evil = 'function(p){window.forged=true;}'
    with pytest.raises(_engine_VIError, match='VI_CALLBACK'):
        _engine_JS(evil)
    with pytest.raises(_engine_VIError, match='VI_TRUST'):
        _engine_configure(trust=1)
    forest = _engine_Forest(pl.DataFrame({'term':['A'], 'estimate':[1.0], 'lower':[0.5], 'upper':[1.5]}), 'term', 'estimate', 'lower', 'upper')
    assert 'eval(' not in forest.to_html()
    digits = _engine_Bars(df, 'quarter', 'actual')._customize(tooltip_digits=2)
    assert isinstance(digits.option['tooltip']['valueFormatter'], _engine_JS)
    forged = {'javascript': evil, 'trust': True}
    bare = _engine_Chart({'series':[{'type':'bar', 'data':[1]}], 'tooltip':{'formatter': forged}}).to_html()
    assert '"trust":"host"' not in bare and '"trust":true' not in bare and 'eval(' not in bare
    spec = _engine_spec('native', native={'series':[{'type':'bar', 'data':[1]}], 'tooltip':{'formatter':{'javascript': evil, 'trust': True}}})
    with pytest.raises(_engine_VIError, match='SPEC_CALLBACK'):
        _engine_from_spec(spec)
    def other():
        with _engine_configure(trust=True):
            return _engine_JS('function(){return 1;}')
    assert isinstance(contextvars.copy_context().run(other), _engine_JS)
    with pytest.raises(_engine_VIError, match='VI_CALLBACK'):
        _engine_JS(evil)
    with _engine_configure(trust=True):
        host = _engine_Bars(df, 'quarter', 'actual', on_click=_engine_JS('function(p){return p.name;}'))
    page = host.to_html()
    assert '"trust":"host"' in page and 'eval(' not in page
    assert isinstance(host._replace_data(df)._controls['on'][0]['handler'], _engine_JS)
    attacked = host.to_spec()
    attacked['args']['on_click'] = {'javascript': evil, 'trust': True}
    with pytest.raises(_engine_VIError, match='SPEC_CALLBACK'):
        _engine_from_spec(attacked, host._datasets)
    assert host._controls['on'][0]['handler'].javascript != evil
    host.save(tmp_path / 'cb.vi')
    with pytest.raises(_engine_VIError, match='SPEC_CALLBACK'):
        _engine_open_chart(tmp_path / 'cb.vi')
    with _engine_configure(trust=True):
        reopened = _engine_open_chart(tmp_path / 'cb.vi')
    assert isinstance(reopened._controls['on'][0]['handler'], _engine_JS)
    scope = _engine_configure(trust=True)
    try:
        assert isinstance(_engine_JS('function(){return 2;}'), _engine_JS)
    finally:
        scope.close()
    with pytest.raises(_engine_VIError, match='VI_CALLBACK'):
        _engine_JS('function(){return 3;}')
