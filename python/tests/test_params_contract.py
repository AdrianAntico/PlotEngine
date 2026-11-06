"""Focused new public naming/behavior contract; native rendering qualified separately."""
import inspect,typing,keyword
import pytest
import polars as pl
import plotengine as pe
from plotengine._configuration import Configuration,SCHEMA

def data():return pl.DataFrame({'month':['a','b'],'actual':[1.0000000000000002,-0.0],'plan':[3.0,4.0]})

def test_complete_explicit_params_and_callback_signatures():
    interface=SCHEMA['public_api']['interface'];names=[n for n in pe.__all__ if n.endswith('Params')]
    assert len(names)==235
    assert not any(n in pe.__all__ for n in interface['constructors'])
    for native,fields in interface['constructors'].items():
        name=native[0].upper()+native[1:]+'Params';constructor=getattr(pe,name)
        signature=inspect.signature(constructor);hints=typing.get_type_hints(constructor.__init__)
        assert set(signature.parameters)=={k+'_' if keyword.iskeyword(k) else k for k in fields}
        assert constructor.__doc__ and name in constructor.__doc__
        for key,field in fields.items():
            hostkey=key+'_' if keyword.iskeyword(key) else key
            assert signature.parameters[hostkey].kind is inspect.Parameter.KEYWORD_ONLY
            if field['kind']=='params':assert key in pe.__all__ and getattr(pe,key)
            if field['kind']=='js':assert key.endswith('JS') and 'JS' in str(hints[hostkey])
        assert all(p.kind not in (p.VAR_POSITIONAL,p.VAR_KEYWORD) for p in signature.parameters.values())

def test_ordinary_title_composes_without_ambiguity_and_preserves_values(tmp_path):
    supplied=data()
    chart=pe.Lines(supplied,x='month',y=['actual','plan'],title='Revenue',TitleParams=pe.TitleParams(subtext='Supplied comparison',TextStyleParams=pe.TextStyleParams(fontSize=24)),AxisParams=pe.AxisParams(axis='y',name='Value'),LegendParams=pe.LegendParams(show=True),DataZoomParams=pe.DataZoomParams(type='slider'))
    before=pe.PlotOption(chart);assert before['title']['text']=='Revenue';assert before['title']['textStyle']['fontSize']==24
    edited=pe.Update(chart,title='Revised',SeriesParams=pe.SeriesParams(target=['actual','plan'],LineStyleParams=pe.LineStyleParams(width=[2,4])))
    after=pe.PlotOption(edited);assert after['dataset']==before['dataset'];assert after['title']['text']=='Revised';assert pe.PlotOption(chart)==before
    pe.Save(edited,tmp_path/'chart.json');restored=pe.Open(tmp_path/'chart.json');assert pe.PlotOption(restored)['dataset']==before['dataset']
    with pytest.raises(ValueError,match='conflict'):pe.Lines(supplied,x='month',y='actual',title='A',TitleParams=pe.TitleParams(text='B'))
    with pytest.raises(TypeError,match='ordinary'):pe.TitleParams(text=pe.TextStyleParams(fontSize=2))
    with pytest.raises(TypeError,match='matching'):pe.Lines(supplied,x='month',y='actual',TitleParams=pe.LegendParams(show=True))

def test_js_names_remain_explicit_mutually_exclusive_and_trusted():
    pe.Trust(True)
    try:
        js=pe.JS('function(p){return p.name;}')
        assert pe.TooltipParams(formatterJS=js).native()['formatter']==js
        with pytest.raises(ValueError,match='mutually exclusive'):pe.TooltipParams(formatter='{b}',formatterJS=js)
        with pytest.raises(TypeError,match='ordinary'):pe.TooltipParams(formatter=js)
        with pytest.raises(TypeError,match='requires JS'):pe.TooltipParams(formatterJS='function(p){return p.name;}')
    finally:pe.Trust(False)
    with pytest.raises(Exception,match='CALLBACK'):pe.JS('function(p){return p.name;}')

def test_typed_native_layers_and_role_collision():
    native=pe.NativeChart(SeriesParams=pe.SeriesParams(type='line',data=[1.0,2.0]),AxisParams=[pe.AxisParams(axis='x',type='category',data=['a','b']),pe.AxisParams(axis='y',type='value')],title='Native')
    assert pe.PlotOption(native)['title']['text']=='Native'
    supplied=pl.DataFrame({'study':['A','B'],'estimate':[1.,2.],'lower':[.5,1.5],'upper':[1.5,2.5]})
    forest=pe.Forest(supplied,label='study',estimate='estimate',lower='lower',upper='upper',LabelParams=pe.LabelParams(fontSize=16))
    assert 'LabelParams' in inspect.signature(pe.Forest).parameters
    assert pe.PlotOption(forest)['series'][0]['data']
    layer=pe.LineLayer(y='plan',LineStyleParams=pe.LineStyleParams(width=3))
    chart=pe.Bars(data(),x='month',y='actual',layers=[layer])
    assert len(pe.PlotOption(chart)['series'])==2


def test_label_templates_require_encoded_dimensions():
    data=pl.DataFrame({'x':['A','B'],'y':[1.0000000000000002,-0.0],'caption':['First','Second']})
    chart=pe.Bars(data=data,x='x',y='y',LabelParams=pe.LabelParams(show=True,formatter='{@y}'))
    with pytest.raises(ValueError,match='unencoded dimension'):
        pe.Update(chart,LabelParams=pe.LabelParams(formatter='{@caption}'))
    with pytest.raises(ValueError,match='unencoded dimension'):
        pe.Bars(data=data,x='x',y='y',LabelParams=pe.LabelParams(formatter='{@[2]}'))
    pe.Update(chart,LabelParams=pe.LabelParams(formatter='{@[1]}'))


def test_native_component_collections_keep_declared_cardinality():
    chart=pe.Lines(data=pl.DataFrame({'x':[1.,2.],'y':[3.,4.]}),x='x',y='y',
        DataZoomParams=[pe.DataZoomParams(type='inside'),pe.DataZoomParams(type='slider')],
        TitleParams=[pe.TitleParams(text='First'),pe.TitleParams(text='Second')])
    option=pe.PlotOption(chart)
    assert [z['type'] for z in option['dataZoom']]==['inside','slider']
    assert [t['text'] for t in option['title']]==['First','Second']


def test_supplied_label_role_defaults_do_not_become_presentation_defaults():
    nodes=pl.DataFrame({'id':['a','b'],'label':['First','Second']})
    links=pl.DataFrame({'source':['a'],'target':['b'],'value':[2.]})
    chart=pe.Network(data=nodes,relationships=links)
    assert pe.PlotOption(chart)['series'][0]['type']=='graph'
    assert inspect.signature(pe.Network).parameters['label'].default=='label'
    assert inspect.signature(pe.Network).parameters['LabelParams'].default is inspect.signature(pe.Network).parameters['TitleParams'].default


def test_axis_selector_routes_only_native_components():
    with pytest.raises(ValueError,match='axis selector'):
        pe.AxisParams(axis='legacyMinMaxDontInverse')
    chart=pe.Lines(data=pl.DataFrame({'x':[1.,2.],'y':[3.,4.]}),x='x',y='y',legacyMinMaxDontInverseAxis=True)
    assert pe.PlotOption(chart)['legacyMinMaxDontInverseAxis'] is True


def test_title_native_contexts_are_not_flattened_aliases():
    data=pl.DataFrame({'x':[1.,2.],'y':[3.,4.]})
    with pytest.raises(ValueError,match='not applicable'):
        pe.Lines(data=data,x='x',y='y',TitleParams=pe.TitleParams(fontSize=24))
    # fontSize is a genuine native Gauge title field, not a root-title alias.
    assert pe.TitleParams(fontSize=24).native()=={'fontSize':24}
    gauge=pe.Gauge(data=pl.DataFrame({'name':['Supplied'],'value':[50.]}),label='name',value='value',min=0,max=100)
    series=pe.PlotOption(gauge)['series'][0]
    changed=pe.Update(gauge,SeriesParams=pe.SeriesParams(target=series.get('id') or series['name'],TitleParams=pe.TitleParams(fontSize=24)))
    assert pe.PlotOption(changed)['series'][0]['title']['fontSize']==24
