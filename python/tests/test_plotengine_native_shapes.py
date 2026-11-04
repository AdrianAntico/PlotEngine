import pytest
import plotengine as pe

def test_native_array_aliases_and_elements():
    assert pe.LineStyle(type=[4,2]).native()['type']==[4,2]
    for value in (['bad'],[float('inf')],[True]):
        with pytest.raises(ValueError,match='union/array/tuple'):pe.LineStyle(type=value)
    assert pe.BrushStyle(toolbox=['rect','polygon']).native()['toolbox']==['rect','polygon']
    with pytest.raises(ValueError,match='union/array/tuple'):pe.BrushStyle(toolbox=['invented'])

def test_nested_gradient_stops_have_native_element_types():
    gradient=pe.LinearGradientObjectStyle(type='linear',x=0,y=0,x2=1,y2=0,global_=False,colorStops=[pe.GradientColorStopStyle(offset=0,color='red'),pe.GradientColorStopStyle(offset=1,color='blue')])
    assert gradient.native()['colorStops'][1]=={'offset':1,'color':'blue'}
    with pytest.raises((TypeError,ValueError)):pe.LinearGradientObjectStyle(colorStops=[pe.TitleStyle(text='wrong object')])


def test_native_fixed_length_tuples():
    assert pe.DataZoomStyle(rangeMode=['value','percent']).native()['rangeMode']==['value','percent']
    for value in (['value'],['value','percent','value'],['value','bad']):
        with pytest.raises(ValueError,match='union/array/tuple'):pe.DataZoomStyle(rangeMode=value)

def test_pinned_gl_camera_and_material_unions():
    control=pe.ViewControlStyle(projection='isometric',center=[1,2,3],rotateSensitivity=[.5,1.5])
    assert control.native()['center']==[1,2,3]
    assert pe.Grid3DStyle(viewControl=control).native()['viewControl']['projection']=='isometric'
    for config in (dict(projection='invented'),dict(center=[1,2]),dict(rotateSensitivity=[1,2,3]),dict(autoRotateDirection='random')):
        with pytest.raises(ValueError,match='union/array/tuple|accepted values'):pe.ViewControlStyle(**config)
    assert pe.RealisticMaterialStyle(textureTiling=[2,3]).native()['textureTiling']==[2,3]
    with pytest.raises((TypeError,ValueError),match='native declared types'):pe.Grid3DStyle(boxWidth='wrong')


def test_native_records_and_pinned_easing_literals():
    assert pe.LegendStyle(selected={'A':True,'B':False}).native()['selected']=={'A':True,'B':False}
    with pytest.raises(ValueError,match='union/array/tuple'):pe.LegendStyle(selected={'A':'yes'})
    assert pe.EChartsStyle(animationEasing='cubicInOut').native()['animationEasing']=='cubicInOut'
    with pytest.raises(ValueError,match='accepted values'):pe.EChartsStyle(animationEasing='invented')
    assert pe.MarkLineStyle(type='min').native()['type']=='min'
    assert pe.AxisStyle(boundaryGap=False).native()['boundaryGap'] is False
    assert pe.AxisStyle(boundaryGap=[0,'10%']).native()['boundaryGap']==[0,'10%']


def test_concrete_generic_line_states_construct_update_and_reopen(tmp_path):
    import polars as pl
    data=pl.DataFrame({'x':[1.,2.],'y':[-0.,1.0000000000000002]})
    state=pe.LineSeriesVariant1EmphasisStyle(focus='series',lineStyle=pe.LineSeriesVariant1EmphasisLineStyle(width='bolder'))
    c=pe.Lines(data,x='x',y='y',LineSeriesVariant1EmphasisStyle=state)
    assert pe.PlotOption(c)['series'][0]['emphasis']['lineStyle']['width']=='bolder'
    edited=pe.Update(c,SeriesStyle=pe.SeriesStyle(series='y',emphasis=pe.LineSeriesVariant1EmphasisStyle(focus='self')))
    assert pe.PlotOption(edited)['series'][0]['emphasis']['focus']=='self'
    assert pe.PlotOption(edited)['dataset']==pe.PlotOption(c)['dataset']
    pe.Save(edited,tmp_path/'states.json')
    assert pe.PlotOption(pe.Open(tmp_path/'states.json'))==pe.PlotOption(edited)


def test_native_emphasis_basis_literal_preserves_refusals():
    from plotengine.basis import refuse
    refuse({'series':[{'emphasis':{'lineStyle':{'width':'bolder'}}}]})
    for value in ('invented',False,float('inf')):
        with pytest.raises(Exception,match='CONFIG_INVALID'):
            refuse({'series':[{'emphasis':{'lineStyle':{'width':value}}}]})
    with pytest.raises((TypeError,ValueError)):
        pe.LineStyle(width='bolder')


def test_objects_with_callbacks_and_arrays_of_objects_keep_native_shape():
    label=pe.AxisPointerOptionLabelStyle(precision='auto')
    assert pe.AxisPointerStyle(label=label).native()['label']=={'precision':'auto'}
    assert pe.AxisPointerStyle(seriesDataIndices=[]).native()['seriesDataIndices']==[]
    item=pe.CommonAxisPointerOptionSeriesDataIndicesStyle(seriesIndex=0,dataIndex=1,dataIndexInside=1)
    assert pe.AxisPointerStyle(seriesDataIndices=[item]).native()['seriesDataIndices'][0]['dataIndex']==1
    with pytest.raises((TypeError,ValueError)):
        pe.AxisPointerStyle(seriesDataIndices=item)


def test_pinned_browser_stroke_domains_are_discoverable_and_closed():
    assert pe.LineStyle(cap='round',join='bevel').native()=={'cap':'round','join':'bevel'}
    with pytest.raises(ValueError,match='accepted values'):pe.LineStyle(cap='invented')
    with pytest.raises(ValueError,match='accepted values'):pe.LineStyle(join='invented')


def test_source_conditionals_intersections_dates_and_explicit_clears():
    from datetime import date,datetime,timezone
    assert pe.BarSeriesStyle(seriesLayoutBy='row').native()['seriesLayoutBy']=='row'
    with pytest.raises(ValueError):pe.BarSeriesStyle(seriesLayoutBy='invented')
    with pe.Trust(True):
        cb=pe.JS('function(p){return 4;}')
        assert pe.ChordSeriesStyle(symbolSize=cb).native()['symbolSize'] is cb
    assert pe.TitleStyle(coord=date(2020,1,2)).native()['coord']=='2020-01-02'
    assert pe.TitleStyle(coord=[datetime(2020,1,2,tzinfo=timezone.utc),None]).native()['coord']==['2020-01-02T00:00:00+00:00',None]
    assert pe.TitleStyle(text=None).native()=={'text':None}
    assert pe.TitleStyle().native()=={}
    assert pe.SeriesAnyStyle(animation=False).native()=={'animation':False}
    with pytest.raises((TypeError,ValueError)):pe.SeriesAnyStyle(animation='no')
    assert pe.Bar3DSeriesStyle(animationThreshold=42).native()['animationThreshold']==42
    with pytest.raises((TypeError,ValueError)):pe.Bar3DSeriesStyle(animationThreshold='no')


def test_recovered_native_array_items_update_and_archive_exact_values(tmp_path):
    import struct
    items=[pe.BarDataItemStyle(name='A',value=-0.0,itemStyle=pe.BarItemStyle(color='#ff5500')),pe.BarDataItemStyle(name='B',value=1.0000000000000002)]
    c=pe.NativeChart(series=pe.BarSeriesVariant1Style(id='native-bars',data=items),AxisStyle=[pe.AxisStyle(axis='x',type='category',data=['A','B']),pe.AxisStyle(axis='y',type='value')])
    before=pe.PlotOption(c)
    edited=pe.Update(c,SeriesStyle=pe.SeriesStyle(series='native-bars',itemStyle=pe.BarItemStyle(opacity=.6)))
    after=pe.PlotOption(edited)
    assert after['series'][0]['data']==before['series'][0]['data']
    assert after['series'][0]['id']=='native-bars'
    pe.Save(edited,tmp_path/'native-items.json')
    reopened=pe.PlotOption(pe.Open(tmp_path/'native-items.json'))
    for item,value in zip(reopened['series'][0]['data'],[-0.0,1.0000000000000002]):
        assert struct.pack('>d',item['value'])==struct.pack('>d',value)
    with pytest.raises((TypeError,ValueError)):
        pe.BarSeriesVariant1Style(data=[pe.TitleStyle(text='wrong item')])


def test_mapped_native_visual_channels_are_explicit_and_keep_science(tmp_path):
    range_=pe.VisualOptionBaseStyle(color=['#112233','#aabbcc'],opacity=[.2,.9])
    mapping=pe.ContinuousVisualMapStyle(min=0,max=1,inRange=range_)
    c=pe.NativeChart(series=pe.HeatmapSeriesVariant1Style(id='native-map',data=[[0,0,-0.0],[1,1,1.0000000000000002]]),AxisStyle=[pe.AxisStyle(axis='x',type='category',data=['A','B']),pe.AxisStyle(axis='y',type='category',data=['C','D'])],ContinuousVisualMapStyle=mapping)
    assert pe.PlotOption(c)['visualMap']['inRange']['color']==['#112233','#aabbcc']
    old=pe.PlotOption(c)['series']
    updated=pe.Update(c,ContinuousVisualMapStyle=pe.ContinuousVisualMapStyle(inRange=pe.VisualOptionBaseStyle(color=['#ff0000','#0000ff'])))
    assert pe.PlotOption(updated)['series']==old
    restyled=pe.Update(updated,theme='studio')
    assert pe.PlotOption(restyled)['visualMap']['inRange']['color']==['#ff0000','#0000ff']
    pe.Save(updated,tmp_path/'visual-range.json')
    assert pe.PlotOption(pe.Open(tmp_path/'visual-range.json'))['series']==old
    with pytest.raises((TypeError,ValueError)):
        pe.VisualOptionBaseStyle(opacity=['low','high'])


def test_upstream_open_data_values_have_portable_guards_not_opaque_options():
    c=pe.CustomSeriesStyle(data=[[0,None,1.0000000000000002],{'value':None}])
    assert c.native()['data'][0][1] is None
    with pytest.raises((TypeError,ValueError)):pe.CustomSeriesStyle(data=[[float('inf')]])
    with pytest.raises((TypeError,ValueError)):pe.CustomSeriesStyle(data=[[object()]])
    with pe.Trust(True):
        wrapped=pe.TooltipStyle(formatter=pe.JS('function(){return "value";}'))
        assert pe.GridStyle(tooltip=wrapped).native()['tooltip']['formatter'] is wrapped.native()['formatter']
    with pytest.raises(TypeError,match='opaque dictionary'):pe.GridStyle(tooltip={'formatter':'bad bag'})


def test_gl_typed_arrays_and_positive_geometry_shape_preserve_values():
    assert pe.SurfaceSeriesStyle(dataShape=[2,3]).native()['dataShape']==[2,3]
    for bad in ([2],[2,3,4],[0,2],[1.5,2]):
        with pytest.raises(ValueError):pe.SurfaceSeriesStyle(dataShape=bad)
    assert pe.Scatter3DSeriesStyle(symbolSize=[4,6]).native()['symbolSize']==[4,6]
    assert pe.Grid3DOptionSplitAreaAreaStyle(color=['#112233','#aabbcc']).native()['color']==['#112233','#aabbcc']
    with pytest.raises(ValueError):pe.Scatter3DSeriesStyle(symbolSize=[4,'bad'])
    for key in ('data','nodes','edges','links'):
        value=[pe.GraphEdgeItemObjectStyle(source='a',target='b',value=1.0000000000000002)] if key in ('edges','links') else [[0,1,-0.0]]
        # Native raw data is supplied data; style objects remain typed.
        cfg=pe.GraphGLSeriesStyle(**{key:value})
        assert cfg.native()[key]==[v.native() if hasattr(v,'native') else v for v in value]


def test_host_object_expressions_reuse_explicit_trust_and_safe_export_boundary(tmp_path):
    with pe.Trust(True):
        value=pe.ImagePatternObjectStyle(image=pe.JS("document.createElement('canvas')"),repeat='repeat')
        c=pe.NativeChart(series=pe.BarSeriesVariant1Style(id='host-bars',data=[1.,2.]),AxisStyle=[pe.AxisStyle(axis='x',type='category',data=['A','B']),pe.AxisStyle(axis='y',type='value')],ItemStyle=pe.ItemStyle(color=value))
        changed=pe.Update(c,ItemStyle=pe.ItemStyle(color=value))
        pe.Save(changed,tmp_path/'host.json')
    assert isinstance(pe.PlotOption(changed)['series'][0]['itemStyle']['color']['image'],pe.JS)
    with pytest.raises(Exception):pe.Open(tmp_path/'host.json')
    with pytest.raises(Exception):pe.DataOnlyOption(changed)
    with pytest.raises((TypeError,ValueError)):pe.ImagePatternObjectStyle(image=object())
    assert pe.ImagePatternObjectStyle(image='literal-url').native()['image']=='literal-url'


def test_native_methods_use_canonical_names_not_parameter_artifacts():
    import inspect
    assert 'mapper' in inspect.signature(pe.AxisPointerLinkStyle).parameters
    assert 'targetAxisInfo' not in inspect.signature(pe.AxisPointerLinkStyle).parameters
    for name in ('project','unproject','stream'):assert name in inspect.signature(pe.GeoProjectionStyle).parameters
    assert 'point' not in inspect.signature(pe.GeoProjectionStyle).parameters
    assert 'outStream' not in inspect.signature(pe.GeoProjectionStyle).parameters
    assert not any(hasattr(pe,name) for name in ('ZRTextStyle','PathStyle','CallbackDataParamsStyle','TooltipPositionCallbackParamsStyle'))
    with pe.Trust(True):
        cb=pe.JS('function(v){return v;}')
        assert pe.AxisPointerLinkStyle(mapper=cb).native()['mapper'] is cb
        projection=pe.GeoProjectionStyle(project=cb,unproject=cb)
        assert projection.native()['project'] is cb


def test_finite_native_mapped_keys_and_nested_category_values():
    item=pe.AngleAxisOptionDataStyle(value=1.0000000000000002)
    axis=pe.AxisStyle(axis='x',type='category',data=[item])
    assert axis.native()['data'][0]['value']==1.0000000000000002
    legend=pe.LegendStyle(itemStyle=pe.LegendItemStyle(color='inherit',borderWidth='auto'),lineStyle=pe.LegendLineStyle(width='auto',color='inherit'))
    assert legend.native()['itemStyle']['borderWidth']=='auto'
    formatter=pe.TimeAxisLabelFormatterDictionaryStyle(year='{yyyy}',month=pe.TimeAxisLabelFormatterUpperDictionaryStyle(day='{dd}'))
    assert pe.AxisLabelStyle(formatter=formatter).native()['formatter']=={'year':'{yyyy}','month':{'day':'{dd}'}}
    with pytest.raises((ValueError,TypeError)):pe.TimeAxisLabelFormatterDictionaryStyle(year=42)
    magic=pe.ToolboxMagicTypeFeatureStyle(option={'line':pe.LineSeriesStyle(smooth=True)},title={'line':'Lines'})
    assert magic.native()['option']['line']['smooth'] is True
    with pytest.raises((ValueError,TypeError)):pe.ToolboxMagicTypeFeatureStyle(title={'invented':'No'})
    with pe.Trust(True):
        callback=pe.JS('function(event){return false;}')
        assert pe.GroupPropsStyle(onclick=callback).native()['onclick'] is callback
    with pytest.raises((TypeError,ValueError)):pe.GraphGLSeriesStyle(center=[0,0])
    with pytest.raises((TypeError,ValueError)):pe.GraphGLSeriesOptionForceAtlas2Style(initLayout='random')
