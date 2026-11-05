import pytest
import plotengine as pe

def test_native_array_aliases_and_elements():
    assert pe.lineStyle(type=[4,2]).native()['type']==[4,2]
    for value in (['bad'],[float('inf')],[True]):
        with pytest.raises(ValueError,match='union/array/tuple'):pe.lineStyle(type=value)
    assert pe.brush(toolbox=['rect','polygon']).native()['toolbox']==['rect','polygon']
    with pytest.raises(ValueError,match='union/array/tuple'):pe.brush(toolbox=['invented'])

def test_nested_gradient_stops_have_native_element_types():
    gradient=pe.areaColor(type='linear',x=0,y=0,x2=1,y2=0,global_=False,colorStops=[pe.colorStops(offset=0,color='red'),pe.colorStops(offset=1,color='blue')])
    assert gradient.native()['colorStops'][1]=={'offset':1,'color':'blue'}
    with pytest.raises((TypeError,ValueError)):pe.areaColor(colorStops=[pe.title(text='wrong object')])


def test_native_fixed_length_tuples():
    assert pe.dataZoom(rangeMode=['value','percent']).native()['rangeMode']==['value','percent']
    for value in (['value'],['value','percent','value'],['value','bad']):
        with pytest.raises(ValueError,match='union/array/tuple'):pe.dataZoom(rangeMode=value)

def test_pinned_gl_camera_and_material_unions():
    control=pe.viewControl(projection='isometric',center=[1,2,3],rotateSensitivity=[.5,1.5])
    assert control.native()['center']==[1,2,3]
    assert pe.grid3D(viewControl=control).native()['viewControl']['projection']=='isometric'
    for config in (dict(projection='invented'),dict(center=[1,2]),dict(rotateSensitivity=[1,2,3]),dict(autoRotateDirection='random')):
        with pytest.raises(ValueError,match='union/array/tuple|accepted values'):pe.viewControl(**config)
    assert pe.realisticMaterial(textureTiling=[2,3]).native()['textureTiling']==[2,3]
    with pytest.raises((TypeError,ValueError),match='native declared types'):pe.grid3D(boxWidth='wrong')


def test_native_records_and_pinned_easing_literals():
    assert pe.legend(selected={'A':True,'B':False}).native()['selected']=={'A':True,'B':False}
    with pytest.raises(ValueError,match='union/array/tuple'):pe.legend(selected={'A':'yes'})
    assert pe.option(animationEasing='cubicInOut').native()['animationEasing']=='cubicInOut'
    with pytest.raises(ValueError,match='accepted values'):pe.option(animationEasing='invented')
    assert pe.data(type='min').native()['type']=='min'
    assert pe.axis(boundaryGap=False).native()['boundaryGap'] is False
    assert pe.axis(boundaryGap=[0,'10%']).native()['boundaryGap']==[0,'10%']


def test_concrete_generic_line_states_construct_update_and_reopen(tmp_path):
    import polars as pl
    data=pl.DataFrame({'x':[1.,2.],'y':[-0.,1.0000000000000002]})
    state=pe.emphasis(focus='series',lineStyle=pe.lineStyle(width='bolder'))
    c=pe.Lines(data,x='x',y='y',emphasis=state)
    assert pe.PlotOption(c)['series'][0]['emphasis']['lineStyle']['width']=='bolder'
    edited=pe.Update(c,series=pe.series(target='y',emphasis=pe.emphasis(focus='self')))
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
        import polars as pl
        pe.Update(pe.Lines(pl.DataFrame({'x':[1.],'y':[2.]}),x='x',y='y'),lineStyle=pe.lineStyle(width='bolder'))


def test_objects_with_callbacks_and_arrays_of_objects_keep_native_shape():
    label=pe.label(precision='auto')
    assert pe.axisPointer(label=label).native()['label']=={'precision':'auto'}
    assert pe.axisPointer(seriesDataIndices=[]).native()['seriesDataIndices']==[]
    item=pe.seriesDataIndices(seriesIndex=0,dataIndex=1,dataIndexInside=1)
    assert pe.axisPointer(seriesDataIndices=[item]).native()['seriesDataIndices'][0]['dataIndex']==1
    with pytest.raises((TypeError,ValueError)):
        import polars as pl
        pe.Update(pe.Lines(pl.DataFrame({'x':[1.],'y':[2.]}),x='x',y='y'),axisPointer=pe.axisPointer(seriesDataIndices=item))


def test_pinned_browser_stroke_domains_are_discoverable_and_closed():
    assert pe.lineStyle(cap='round',join='bevel').native()=={'cap':'round','join':'bevel'}
    with pytest.raises(ValueError,match='accepted values'):pe.lineStyle(cap='invented')
    with pytest.raises(ValueError,match='accepted values'):pe.lineStyle(join='invented')


def test_source_conditionals_intersections_dates_and_explicit_clears():
    from datetime import date,datetime,timezone
    assert pe.series(type='bar', seriesLayoutBy='row').native()['seriesLayoutBy']=='row'
    with pytest.raises(ValueError):pe.series(type='bar', seriesLayoutBy='invented')
    with pe.Trust(True):
        cb=pe.JS('function(p){return 4;}')
        assert pe.series(type='chord', symbolSize=cb).native()['symbolSize'] is cb
    assert pe.title(coord=date(2020,1,2)).native()['coord']=='2020-01-02'
    assert pe.title(coord=[datetime(2020,1,2,tzinfo=timezone.utc),None]).native()['coord']==['2020-01-02T00:00:00+00:00',None]
    assert pe.title(text=None).native()=={'text':None}
    assert pe.title().native()=={}
    assert pe.series(animation=False).native()=={'animation':False}
    with pytest.raises((TypeError,ValueError)):pe.series(animation='no')
    assert pe.series(type='bar3D', animationThreshold=42).native()['animationThreshold']==42
    with pytest.raises((TypeError,ValueError)):pe.series(type='bar3D', animationThreshold='no')


def test_recovered_native_array_items_update_and_archive_exact_values(tmp_path):
    import struct
    items=[pe.data(name='A',value=-0.0,itemStyle=pe.itemStyle(color='#ff5500')),pe.data(name='B',value=1.0000000000000002)]
    c=pe.NativeChart(series=pe.series(type='bar', id='native-bars',data=items),axis=[pe.axis(axis='x',type='category',data=['A','B']),pe.axis(axis='y',type='value')])
    before=pe.PlotOption(c)
    edited=pe.Update(c,series=pe.series(target='native-bars',itemStyle=pe.itemStyle(opacity=.6)))
    after=pe.PlotOption(edited)
    assert after['series'][0]['data']==before['series'][0]['data']
    assert after['series'][0]['id']=='native-bars'
    pe.Save(edited,tmp_path/'native-items.json')
    reopened=pe.PlotOption(pe.Open(tmp_path/'native-items.json'))
    for item,value in zip(reopened['series'][0]['data'],[-0.0,1.0000000000000002]):
        assert struct.pack('>d',item['value'])==struct.pack('>d',value)
    with pytest.raises((TypeError,ValueError)):
        pe.series(type='bar', data=[pe.title(text='wrong item')])


def test_mapped_native_visual_channels_are_explicit_and_keep_science(tmp_path):
    range_=pe.inRange(color=['#112233','#aabbcc'],opacity=[.2,.9])
    mapping=pe.visualMap(min=0,max=1,inRange=range_)
    c=pe.NativeChart(series=pe.series(type='heatmap', id='native-map',data=[[0,0,-0.0],[1,1,1.0000000000000002]]),axis=[pe.axis(axis='x',type='category',data=['A','B']),pe.axis(axis='y',type='category',data=['C','D'])],visualMap=mapping)
    assert pe.PlotOption(c)['visualMap']['inRange']['color']==['#112233','#aabbcc']
    old=pe.PlotOption(c)['series']
    updated=pe.Update(c,visualMap=pe.visualMap(inRange=pe.inRange(color=['#ff0000','#0000ff'])))
    assert pe.PlotOption(updated)['series']==old
    restyled=pe.Update(updated,theme='studio')
    assert pe.PlotOption(restyled)['visualMap']['inRange']['color']==['#ff0000','#0000ff']
    pe.Save(updated,tmp_path/'visual-range.json')
    assert pe.PlotOption(pe.Open(tmp_path/'visual-range.json'))['series']==old
    with pytest.raises((TypeError,ValueError)):
        pe.inRange(opacity=['low','high'])


def test_upstream_open_data_values_have_portable_guards_not_opaque_options():
    c=pe.series(type='custom', data=[[0,None,1.0000000000000002],{'value':None}])
    assert c.native()['data'][0][1] is None
    with pytest.raises((TypeError,ValueError)):pe.series(type='custom', data=[[float('inf')]])
    with pytest.raises((TypeError,ValueError)):pe.series(type='custom', data=[[object()]])
    with pe.Trust(True):
        wrapped=pe.tooltip(formatter=pe.JS('function(){return "value";}'))
        assert pe.grid(tooltip=wrapped).native()['tooltip']['formatter'] is wrapped.native()['formatter']
    with pytest.raises(TypeError,match='opaque dictionary'):pe.grid(tooltip={'formatter':'bad bag'})


def test_gl_typed_arrays_and_positive_geometry_shape_preserve_values():
    assert pe.series(type='surface', dataShape=[2,3]).native()['dataShape']==[2,3]
    for bad in ([2],[2,3,4],[0,2],[1.5,2]):
        with pytest.raises(ValueError):pe.series(type='surface', dataShape=bad)
    assert pe.series(type='scatter3D', symbolSize=[4,6]).native()['symbolSize']==[4,6]
    assert pe.areaStyle(color=['#112233','#aabbcc']).native()['color']==['#112233','#aabbcc']
    with pytest.raises(ValueError):pe.series(type='scatter3D', symbolSize=[4,'bad'])
    for key in ('data','nodes','edges','links'):
        value=[getattr(pe,key)(source='a',target='b',value=1.0000000000000002)] if key in ('edges','links') else [[0,1,-0.0]]
        # Native raw data is supplied data; style objects remain typed.
        cfg=pe.series(type='graphGL', **{key:value})
        assert cfg.native()[key]==[v.native() if hasattr(v,'native') else v for v in value]


def test_host_object_expressions_reuse_explicit_trust_and_safe_export_boundary(tmp_path):
    with pe.Trust(True):
        value=pe.areaColor(image=pe.JS("document.createElement('canvas')"),repeat='repeat')
        c=pe.NativeChart(series=pe.series(type='bar', id='host-bars',data=[1.,2.]),axis=[pe.axis(axis='x',type='category',data=['A','B']),pe.axis(axis='y',type='value')],itemStyle=pe.itemStyle(color=value))
        changed=pe.Update(c,itemStyle=pe.itemStyle(color=value))
        pe.Save(changed,tmp_path/'host.json')
    assert isinstance(pe.PlotOption(changed)['series'][0]['itemStyle']['color']['image'],pe.JS)
    with pytest.raises(Exception):pe.Open(tmp_path/'host.json')
    with pytest.raises(Exception):pe.DataOnlyOption(changed)
    with pytest.raises((TypeError,ValueError)):pe.areaColor(image=object())
    assert pe.areaColor(image='literal-url').native()['image']=='literal-url'


def test_native_methods_use_canonical_names_not_parameter_artifacts():
    import inspect
    assert 'mapper' in inspect.signature(pe.link).parameters
    assert 'targetAxisInfo' not in inspect.signature(pe.link).parameters
    for name in ('project','unproject','stream'):assert name in inspect.signature(pe.projection).parameters
    assert 'point' not in inspect.signature(pe.projection).parameters
    assert 'outStream' not in inspect.signature(pe.projection).parameters
    assert not any(hasattr(pe,name) for name in ('ZRTextStyle','PathStyle','CallbackDataParamsStyle','TooltipPositionCallbackParamsStyle'))
    with pe.Trust(True):
        cb=pe.JS('function(v){return v;}')
        assert pe.link(mapper=cb).native()['mapper'] is cb
        projection=pe.projection(project=cb,unproject=cb)
        assert projection.native()['project'] is cb


def test_finite_native_mapped_keys_and_nested_category_values():
    item=pe.data(value=1.0000000000000002)
    axis=pe.axis(axis='x',type='category',data=[item])
    assert axis.native()['data'][0]['value']==1.0000000000000002
    legend=pe.legend(itemStyle=pe.itemStyle(color='inherit',borderWidth='auto'),lineStyle=pe.lineStyle(width='auto',color='inherit'))
    assert legend.native()['itemStyle']['borderWidth']=='auto'
    formatter=pe.formatter(year='{yyyy}',month=pe.month(day='{dd}'))
    assert pe.axisLabel(formatter=formatter).native()['formatter']=={'year':'{yyyy}','month':{'day':'{dd}'}}
    with pytest.raises((ValueError,TypeError)):pe.formatter(year=42)
    magic=pe.magicType(option={'line':pe.series(type='line', smooth=True)},title={'line':'Lines'})
    assert magic.native()['option']['line']['smooth'] is True
    with pytest.raises((ValueError,TypeError)):pe.magicType(title={'invented':'No'})
    with pe.Trust(True):
        callback=pe.JS('function(event){return false;}')
        assert pe.enterFrom(onclick=callback).native()['onclick'] is callback
    with pytest.raises((TypeError,ValueError)):pe.series(type='graphGL', center=[0,0])
    with pytest.raises((TypeError,ValueError)):pe.forceAtlas2(initLayout='random')
