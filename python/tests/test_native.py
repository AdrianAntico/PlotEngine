import inspect,json,math
from decimal import Decimal
from datetime import datetime,timezone
import polars as pl
import pytest
import visualization_intelligence as vi
from visualization_intelligence._data import identity

@pytest.fixture
def df():return pl.DataFrame({'quarter':['Q1','Q2','Q3'],'actual':[1.,1.+2**-52,-0.0],'planned':[2.,3.,None],'id':['a','b','c']})

@pytest.mark.parametrize('constructor,kind',[(vi.Bars,'bar'),(vi.Lines,'line'),(vi.Areas,'line'),(vi.Points,'scatter')])
def test_direct_columns_and_isolation(df,constructor,kind):
    before=df.clone();c=constructor(df,'quarter',['actual','planned']);assert c.option['series'][0]['type']==kind
    source=c.option['dataset'][0]['source'];assert isinstance(source,dict);assert source['actual'][1]==1.+2**-52
    assert math.copysign(1,source['actual'][2])==-1;assert source['planned'][-1] is None
    assert df.equals(before);c.option['dataset'][0]['source']['actual'][0]=999;assert c.option['dataset'][0]['source']['actual'][0]==1


def test_named_signature_and_mixed_layers(df):
    params=inspect.signature(vi.Bars).parameters
    assert {'title','x_label','y_label','padding','font_family','layers','native','on_click'}<=set(params)
    c=vi.Bars(df,'quarter','actual',layers=[vi.layer('planned','line',axis=1)],secondary_label='Plan')
    assert [s['type'] for s in c.option['series']]==['bar','line'];assert c.option['series'][1]['yAxisIndex']==1
    assert c.option['yAxis'][1]['name']=='Plan'


def test_group_stack_and_horizontal():
    d=pl.DataFrame({'x':['a','b','a','b'],'g':['one','one','two','two'],'y':[1,2,3,4]})
    c=vi.Bars(d,'x','y',group='g',stacked=True,horizontal=True)
    assert len(c.option['dataset'])==2;assert all(s['stack']=='total' for s in c.option['series']);assert c.option['yAxis']['type']=='category'


def test_lazy_is_explicit(df):
    with pytest.raises(vi.VIError,match='VI_LAZY'):vi.Bars(df.lazy(),'quarter','actual')
    assert vi.materialize(df.lazy().filter(pl.col('id')=='a')).height==1

@pytest.mark.parametrize('value,code',[(2**53+1,'VI_INTEGER'),(float('nan'),'VI_NONFINITE'),(float('inf'),'VI_NONFINITE'),(Decimal('0.1'),'VI_DECIMAL')])
def test_refuses_lossy_transport(value,code):
    with pytest.raises(vi.VIError,match=code):vi.Bars(pl.DataFrame({'x':['a'],'y':[value]}),'x','y')


def test_exact_decimal_and_unused_int64():
    c=vi.Bars(pl.DataFrame({'x':['a'],'y':[Decimal('1.5')],'unused':[2**60]}),'x','y')
    assert c.option['dataset'][0]['source']['y']==[1.5]


def test_pandas_nullable_category_and_caller():
    pd=pytest.importorskip('pandas')
    d=pd.DataFrame({'x':pd.Categorical(['a','b']),'y':pd.array([1,None],dtype='Int64')});before=d.copy(deep=True)
    c=vi.Bars(d,'x','y');assert c.option['dataset'][0]['source']['y']==[1,None]
    pd.testing.assert_frame_equal(d,before)


def test_dates_zones_nanoseconds_and_ipc(tmp_path):
    d=pl.DataFrame({'x':[1_700_000_000_000_000_001],'y':[1.], 'large':[2**60]}).with_columns(pl.col('x').cast(pl.Datetime('ns','UTC')))
    c=vi.Bars(d,'x','y');assert '000000001' in c.option['dataset'][0]['source']['x'][0]
    c.save(tmp_path/'nested'/'date.vi');r=vi.open_chart(tmp_path/'nested'/'date.vi');assert r._datasets['data'].equals(d)
    assert r.option==c.option


def test_style_native_precedence_and_no_data_copy(df,tmp_path):
    c=vi.Bars(df,'quarter','actual',design=vi.design(mode='dark',font_family='Georgia'),native={'title':{'text':'Native'}})
    assert c.option['textStyle']['fontFamily']=='Georgia'
    out=c.customize(title='Ignored by explicit native',font_size=20)
    assert out.option['title']['text']=='Native';assert out._option['dataset'] is c._option['dataset']
    out.save(tmp_path/'edited.vi');assert vi.open_chart(tmp_path/'edited.vi').option==out.option


def test_registry_roundtrip(df,tmp_path):
    reg=vi.DesignRegistry().register('lab',mode='dark',colors='#3377cc',harmony='analogous')
    reg.export(tmp_path/'design.json');reg2=vi.DesignRegistry.open(tmp_path/'design.json')
    c=vi.Bars(df,'quarter','actual',design='lab',registry=reg2);c.save(tmp_path/'design.vi')
    assert vi.open_chart(tmp_path/'design.vi').option==c.option


def test_shared_spec_refs_callbacks_and_modify(df,tmp_path):
    s=vi.spec('Bars','results',mapping={'XVar':'quarter','YVar':'actual'},args={'title':'Prepared'},layers=[{'y':'planned','type':'line','axis':1,'options':{}}],interactions={'on':[{'event':'click','handler':{'javascript':'function(p){window.clicked=p.name;}'}}]})
    c=vi.from_spec(s,{'results':df});assert isinstance(c._controls['on'][0]['handler'],vi.JS)
    assert 'source' not in json.dumps(c.to_spec());out=vi.from_spec(vi.modify_spec(s,args={'title':'Changed'}),{'results':df});assert out.option['title']['text']=='Changed'
    c.save(tmp_path/'s.vi');assert vi.open_chart(tmp_path/'s.vi').to_spec()==s

@pytest.mark.parametrize('patch',[{'version':'99'},{'extra':1},{'family':'os.system'},{'mapping':{'XVar':'missing','YVar':'actual'}}])
def test_invalid_specs_refuse(df,patch):
    s=vi.spec('Bars','d',mapping={'XVar':'quarter','YVar':'actual'});s.update(patch)
    with pytest.raises(vi.VIError):vi.from_spec(s,{'d':df})


def test_native_external_refs_and_plain_strings(df):
    s=vi.spec('native',native={'dataset':{'source':{'data_ref':'d'}},'title':{'text':'function(){bad();}'}})
    c=vi.from_spec(s,{'d':df});assert c.option['dataset']['source']['quarter']==df['quarter'].to_list()
    assert 'function(){bad();}' in c.to_html()


def test_selection_character_keys(df):
    c=vi.Bars(df,'quarter','actual',keys='id',selection_group='linked')
    assert c.option['dataset'][0]['source']['.vi_selection_key']==identity(df,['id'])
    assert identity(pl.DataFrame({'id':['a']}),['id'])==['node:19:character:character2:Va']
    with pytest.raises(vi.VIError,match='VI_IDENTITY'):vi.Bars(df.with_columns(pl.Series('n',[1,2,3])),'quarter','actual',keys='n')

@pytest.mark.parametrize('ctor,kind',[(vi.Surface3D,'surface'),(vi.Points3D,'scatter3D'),(vi.Path3D,'line3D')])
def test_supplied_geometry(ctor,kind,tmp_path):
    d=pl.DataFrame({'x':[0.,1.],'y':[0.,1.],'z':[1.+2**-52,-0.]})
    c=ctor(d,'x','y','z');assert c.option['series'][0]['type']==kind;assert c.option['series'][0]['data'][0][2]==1.+2**-52
    c.save(tmp_path/'geo.vi');assert vi.open_chart(tmp_path/'geo.vi').option==c.option


def test_intervals_do_not_estimate(tmp_path):
    d=pl.DataFrame({'name':['a','b'],'estimate':[2.,3.],'lo':[1.,2.],'hi':[4.,5.]});c=vi.Forest(d,'name','estimate','lo','hi')
    assert c.option['series'][0]['data']==[[2.,'a',1.,4.],[3.,'b',2.,5.]]
    c.save(tmp_path/'interval.vi');assert vi.open_chart(tmp_path/'interval.vi').option==c.option


def test_graph_feedback_empty_and_endpoints():
    n=pl.DataFrame({'id':['a','b'],'label':['Input','Review']});e=pl.DataFrame({'source':['a','b','b'],'target':['b','a','b']})
    c=vi.Scene(n,e);assert len(c.option['series'][0]['links'])==3
    assert len(vi.Scene(n.head(0)).option['series'][0]['data'])==0
    with pytest.raises(vi.VIError,match='VI_RELATIONSHIP'):vi.Scene(n,pl.DataFrame({'source':['bad'],'target':['a']}))


def test_evolution_irregular_scenarios_and_future_styling(tmp_path):
    d=pl.DataFrame({'t':[0,11,0,3],'case':['a','a','b','b'],'id':['n']*4,'value':[1.,2.,3.,4.]})
    c=vi.Evolution(d,'id','value',time='t',keys='id',scenario='case',type='bar')
    assert c._frames['navigation']['time_labels']==['0','11','0','3']
    styled=c.customize(title='Future',font_size=20);assert styled._frames is c._frames;assert styled._frame_ops
    styled.save(tmp_path/'frames.vi');r=vi.open_chart(tmp_path/'frames.vi');assert all(f['widget']['option']['title']['text']=='Future' for f in r._frames['frames'])


def test_composition_edit_save_reopen_export(df,tmp_path):
    a=vi.Bars(df,'quarter','actual');b=vi.Lines(df,'quarter','planned')
    for ctor in [vi.Display,vi.Tabs,vi.Sections]:
        c=ctor(a,b).customize(font_size=18);dest=tmp_path/ctor.__name__;c.save(dest/'edit.vi');r=vi.open_chart(dest/'edit.vi')
        assert len(r.charts)==2;assert all(x.option['textStyle']['fontSize']==18 for x in r.charts)
        assert r.export(dest/'report').exists();assert 'cdn' not in r.to_html().lower().split('<body>')[0][-200:]


def test_asset_provenance_and_discovery():
    import hashlib
    from importlib.resources import files
    m=vi.shared_assets();assert m['source_sha']=='9081d39914ee267eff9cb892abac4728f31c699b'
    for n,v in m['files'].items():assert hashlib.sha256(files('visualization_intelligence').joinpath('assets/'+n).read_bytes()).hexdigest()==v['sha256']
    rows=vi.capabilities('bar');assert rows;assert any(r['python_available'] for r in rows)
