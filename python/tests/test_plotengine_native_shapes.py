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
