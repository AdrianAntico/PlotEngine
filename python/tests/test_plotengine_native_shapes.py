import pytest
import plotengine as pe

def test_native_array_aliases_and_elements():
    assert pe.LineStyleParams(type=[4, 2]).native()['type'] == [4, 2]
    for value in (['bad'], [float('inf')], [True]):
        with pytest.raises(ValueError, match='union/array/tuple'):
            pe.LineStyleParams(type=value)
    assert pe.BrushParams(toolbox=['rect', 'polygon']).native()['toolbox'] == ['rect', 'polygon']
    with pytest.raises(ValueError, match='union/array/tuple'):
        pe.BrushParams(toolbox=['invented'])

def test_nested_gradient_stops_have_native_element_types():
    gradient = pe.AreaColorParams(type='linear', x=0, y=0, x2=1, y2=0, global_=False, ColorStopsParams=pe.ColorStopsParams(ComponentsParams=pe.ComponentsParams(pe.ColorStopsParams(offset=0, color='red'), pe.ColorStopsParams(offset=1, color='blue'))))
    assert gradient.native()['colorStops'][1] == {'offset': 1, 'color': 'blue'}
    with pytest.raises((TypeError, ValueError)):
        pe.AreaColorParams(ColorStopsParams=pe.ColorStopsParams(ComponentsParams=pe.ComponentsParams(pe.TitleParams(text='wrong object'))))

def test_native_fixed_length_tuples():
    assert pe.DataZoomParams(SliderZoomParams=pe.SliderZoomParams(rangeMode=['value', 'percent'])).native()[0]['rangeMode'] == ['value', 'percent']
    for value in (['value'], ['value', 'percent', 'value'], ['value', 'bad']):
        with pytest.raises(ValueError, match='union/array/tuple'):
            pe.DataZoomParams(SliderZoomParams=pe.SliderZoomParams(rangeMode=value))

def test_pinned_gl_camera_and_material_unions():
    control = pe.ViewControlParams(projection='isometric', center=[1, 2, 3], rotateSensitivity=[0.5, 1.5])
    assert control.native()['center'] == [1, 2, 3]
    assert pe.Grid3DParams(ViewControlParams=control).native()['viewControl']['projection'] == 'isometric'
    for config in (dict(projection='invented'), dict(center=[1, 2]), dict(rotateSensitivity=[1, 2, 3]), dict(autoRotateDirection='random')):
        with pytest.raises(ValueError, match='union/array/tuple|accepted values'):
            pe.ViewControlParams(**config)
    assert pe.RealisticMaterialParams(textureTiling=[2, 3]).native()['textureTiling'] == [2, 3]
    with pytest.raises((TypeError, ValueError), match='native declared types'):
        pe.Grid3DParams(boxWidth='wrong')

def test_native_records_and_pinned_easing_literals():
    assert pe.LegendParams(selected={'A': True, 'B': False}).native()['selected'] == {'A': True, 'B': False}
    with pytest.raises(ValueError, match='union/array/tuple'):
        pe.LegendParams(selected={'A': 'yes'})
    assert pe.OptionParams(animationEasing='cubicInOut').native()['animationEasing'] == 'cubicInOut'
    with pytest.raises(ValueError, match='accepted values'):
        pe.OptionParams(animationEasing='invented')
    assert pe.DataParams(type='min').native()['type'] == 'min'
    assert pe.YAxisParams(boundaryGap=False).native()['boundaryGap'] is False
    assert pe.AxisParams(axis='y', boundaryGap=[0, '10%']).native()['yAxis']['boundaryGap'] == [0, '10%']

def test_concrete_generic_line_states_construct_update_and_reopen(tmp_path):
    import polars as pl
    data = pl.DataFrame({'x': [1.0, 2.0], 'y': [-0.0, 1.0000000000000002]})
    state = pe.EmphasisParams(focus='series', LineStyleParams=pe.LineStyleParams(width='bolder'))
    c = pe.Lines(data, x='x', y='y', EmphasisParams=state)
    assert pe.PlotOption(c)['series'][0]['emphasis']['lineStyle']['width'] == 'bolder'
    edited = pe.Update(c, SeriesParams=pe.SeriesParams(target='y', EmphasisParams=pe.EmphasisParams(focus='self')))
    assert pe.PlotOption(edited)['series'][0]['emphasis']['focus'] == 'self'
    assert pe.PlotOption(edited)['dataset'] == pe.PlotOption(c)['dataset']
    pe.Save(edited, tmp_path / 'states.json')
    assert pe.PlotOption(pe.Open(tmp_path / 'states.json')) == pe.PlotOption(edited)

def test_native_emphasis_basis_literal_preserves_refusals():
    from plotengine.basis import refuse
    refuse({'series': [{'emphasis': {'lineStyle': {'width': 'bolder'}}}]})
    for value in ('invented', False, float('inf')):
        with pytest.raises(Exception, match='CONFIG_INVALID'):
            refuse({'series': [{'emphasis': {'lineStyle': {'width': value}}}]})
    with pytest.raises((TypeError, ValueError)):
        import polars as pl
        pe.Update(pe.Lines(pl.DataFrame({'x': [1.0], 'y': [2.0]}), x='x', y='y'), LineStyleParams=pe.LineStyleParams(width='bolder'))

def test_objects_with_callbacks_and_arrays_of_objects_keep_native_shape():
    label = pe.LabelParams(precision='auto')
    assert pe.AxisPointerParams(LabelParams=label).native()['label'] == {'precision': 'auto'}
    assert pe.AxisPointerParams(SeriesDataIndicesParams=pe.SeriesDataIndicesParams(ComponentsParams=pe.ComponentsParams())).native()['seriesDataIndices'] == []
    item = pe.SeriesDataIndicesParams(seriesIndex=0, dataIndex=1, dataIndexInside=1)
    assert pe.AxisPointerParams(SeriesDataIndicesParams=pe.SeriesDataIndicesParams(ComponentsParams=pe.ComponentsParams(item))).native()['seriesDataIndices'][0]['dataIndex'] == 1
    with pytest.raises((TypeError, ValueError)):
        import polars as pl
        pe.Update(pe.Lines(pl.DataFrame({'x': [1.0], 'y': [2.0]}), x='x', y='y'), AxisPointerParams=pe.AxisPointerParams(SeriesDataIndicesParams=item))

def test_pinned_browser_stroke_domains_are_discoverable_and_closed():
    assert pe.LineStyleParams(cap='round', join='bevel').native() == {'cap': 'round', 'join': 'bevel'}
    with pytest.raises(ValueError, match='accepted values'):
        pe.LineStyleParams(cap='invented')
    with pytest.raises(ValueError, match='accepted values'):
        pe.LineStyleParams(join='invented')

def test_source_conditionals_intersections_dates_and_explicit_clears():
    from datetime import date, datetime, timezone
    assert pe.SeriesParams(type='bar', seriesLayoutBy='row').native()['seriesLayoutBy'] == 'row'
    with pytest.raises(ValueError):
        pe.SeriesParams(type='bar', seriesLayoutBy='invented')
    with pe.Trust(True):
        cb = pe.JS('function(p){return 4;}')
        assert pe.SeriesParams(type='chord', symbolSizeJS=cb).native()['symbolSize'] is cb
    assert pe.TitleParams(coord=date(2020, 1, 2)).native()['coord'] == '2020-01-02'
    assert pe.TitleParams(coord=[datetime(2020, 1, 2, tzinfo=timezone.utc), None]).native()['coord'] == ['2020-01-02T00:00:00+00:00', None]
    assert pe.TitleParams(text=None).native() == {'text': None}
    assert pe.TitleParams().native() == {}
    assert pe.SeriesParams(animation=False).native() == {'animation': False}
    with pytest.raises((TypeError, ValueError)):
        pe.SeriesParams(animation='no')
    assert pe.SeriesParams(type='bar3D', animationThreshold=42).native()['animationThreshold'] == 42
    with pytest.raises((TypeError, ValueError)):
        pe.SeriesParams(type='bar3D', animationThreshold='no')

def test_recovered_native_array_items_update_and_archive_exact_values(tmp_path):
    import struct
    items = pe.ComponentsParams(pe.DataParams(name='A', value=-0.0, ItemStyleParams=pe.ItemStyleParams(color='#ff5500')), pe.DataParams(name='B', value=1.0000000000000002))
    c = pe.NativeChart(SeriesParams=pe.SeriesParams(type='bar', id='native-bars', DataParams=pe.DataParams(ComponentsParams=items)), XAxisParams=pe.XAxisParams(type='category', data=['A', 'B']),
    YAxisParams=pe.YAxisParams(type='value'))
    before = pe.PlotOption(c)
    edited = pe.Update(c, SeriesParams=pe.SeriesParams(target='native-bars', ItemStyleParams=pe.ItemStyleParams(opacity=0.6)))
    after = pe.PlotOption(edited)
    assert after['series'][0]['data'] == before['series'][0]['data']
    assert after['series'][0]['id'] == 'native-bars'
    pe.Save(edited, tmp_path / 'native-items.json')
    reopened = pe.PlotOption(pe.Open(tmp_path / 'native-items.json'))
    for item, value in zip(reopened['series'][0]['data'], [-0.0, 1.0000000000000002]):
        assert struct.pack('>d', item['value']) == struct.pack('>d', value)
    with pytest.raises((TypeError, ValueError)):
        pe.SeriesParams(type='bar', DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(pe.TitleParams(text='wrong item'))))

def test_mapped_native_visual_channels_are_explicit_and_keep_science(tmp_path):
    range_ = pe.InRangeParams(color=['#112233', '#aabbcc'], opacity=[0.2, 0.9])
    mapping = pe.VisualMapParams(min=0, max=1, InRangeParams=range_)
    c = pe.NativeChart(SeriesParams=pe.SeriesParams(type='heatmap', id='native-map', data=[[0, 0, -0.0], [1, 1, 1.0000000000000002]]), AxisParams=pe.AxisParams(
        axis=['x', 'y'],
        type='category',
        data=[['A', 'B'], ['C', 'D']],
    ), VisualMapParams=mapping)
    assert pe.PlotOption(c)['visualMap']['inRange']['color'] == ['#112233', '#aabbcc']
    old = pe.PlotOption(c)['series']
    updated = pe.Update(c, VisualMapParams=pe.VisualMapParams(InRangeParams=pe.InRangeParams(color=['#ff0000', '#0000ff'])))
    assert pe.PlotOption(updated)['series'] == old
    restyled = pe.Update(updated, theme='studio')
    assert pe.PlotOption(restyled)['visualMap']['inRange']['color'] == ['#ff0000', '#0000ff']
    pe.Save(updated, tmp_path / 'visual-range.json')
    assert pe.PlotOption(pe.Open(tmp_path / 'visual-range.json'))['series'] == old
    with pytest.raises((TypeError, ValueError)):
        pe.InRangeParams(opacity=['low', 'high'])

def test_upstream_open_data_values_have_portable_guards_not_opaque_options():
    c = pe.SeriesParams(type='custom', data=[[0, None, 1.0000000000000002], {'value': None}])
    assert c.native()['data'][0][1] is None
    with pytest.raises((TypeError, ValueError)):
        pe.SeriesParams(type='custom', data=[[float('inf')]])
    with pytest.raises((TypeError, ValueError)):
        pe.SeriesParams(type='custom', data=[[object()]])
    with pe.Trust(True):
        wrapped = pe.TooltipParams(formatterJS=pe.JS('function(){return "value";}'))
        assert pe.GridParams(TooltipParams=wrapped).native()['tooltip']['formatter'] is wrapped.native()['formatter']
    with pytest.raises(TypeError, match='named Params constructor'):
        pe.GridParams(tooltip={'formatter': 'bad bag'})

def test_gl_typed_arrays_and_positive_geometry_shape_preserve_values():
    assert pe.SeriesParams(type='surface', dataShape=[2, 3]).native()['dataShape'] == [2, 3]
    for bad in ([2], [2, 3, 4], [0, 2], [1.5, 2]):
        with pytest.raises(ValueError):
            pe.SeriesParams(type='surface', dataShape=bad)
    assert pe.SeriesParams(type='scatter3D', symbolSize=[4, 6]).native()['symbolSize'] == [4, 6]
    assert pe.AreaStyleParams(color=['#112233', '#aabbcc']).native()['color'] == ['#112233', '#aabbcc']
    with pytest.raises(ValueError):
        pe.SeriesParams(type='scatter3D', symbolSize=[4, 'bad'])
    for key in ('data', 'nodes', 'edges', 'links'):
        if key in ('edges', 'links'):
            item = getattr(pe, key[0].upper() + key[1:] + 'Params')(source='a', target='b', value=1.0000000000000002)
            value = type(item)(ComponentsParams=pe.ComponentsParams(item))
            expected = [item.native()]
        else:
            value = [[0, 1, -0.0]]
            expected = value
        cfg = pe.SeriesParams(type='graphGL', **{key[0].upper() + key[1:] + 'Params' if key in ('edges', 'links') else key: value})
        assert cfg.native()[key] == expected

def test_host_object_expressions_reuse_explicit_trust_and_safe_export_boundary(tmp_path):
    with pe.Trust(True):
        value = pe.ColorParams(imageJS=pe.JS("document.createElement('canvas')"), repeat='repeat')
        c = pe.NativeChart(SeriesParams=pe.SeriesParams(type='bar', id='host-bars', data=[1.0, 2.0]), XAxisParams=pe.XAxisParams(type='category', data=['A', 'B']),
        YAxisParams=pe.YAxisParams(type='value'), ItemStyleParams=pe.ItemStyleParams(ColorParams=value))
        changed = pe.Update(c, ItemStyleParams=pe.ItemStyleParams(ColorParams=value))
        pe.Save(changed, tmp_path / 'host.json')
    assert isinstance(pe.PlotOption(changed)['series'][0]['itemStyle']['color']['image'], pe.JS)
    with pytest.raises(Exception):
        pe.Open(tmp_path / 'host.json')
    with pytest.raises(Exception):
        pe.DataOnlyOption(changed)
    with pytest.raises((TypeError, ValueError)):
        pe.AreaColorParams(image=object())
    assert pe.AreaColorParams(image='literal-url').native()['image'] == 'literal-url'

def test_native_methods_use_canonical_names_not_parameter_artifacts():
    import inspect
    assert 'mapperJS' in inspect.signature(pe.LinkParams).parameters
    assert 'targetAxisInfo' not in inspect.signature(pe.LinkParams).parameters
    for name in ('projectJS', 'unprojectJS', 'streamJS'):
        assert name in inspect.signature(pe.ProjectionParams).parameters
    assert 'point' not in inspect.signature(pe.ProjectionParams).parameters
    assert 'outStream' not in inspect.signature(pe.ProjectionParams).parameters
    assert not any((hasattr(pe, name) for name in ('ZRTextStyle', 'PathStyle', 'CallbackDataParamsStyle', 'TooltipPositionCallbackParamsStyle')))
    with pe.Trust(True):
        cb = pe.JS('function(v){return v;}')
        assert pe.LinkParams(mapperJS=cb).native()['mapper'] is cb
        projection = pe.ProjectionParams(projectJS=cb, unprojectJS=cb)
        assert projection.native()['project'] is cb

def test_finite_native_mapped_keys_and_nested_category_values():
    item = pe.DataParams(value=1.0000000000000002)
    axis = pe.AxisParams(
        axis='x',
        type='category',
        DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(item)),
    )
    assert axis.native()['xAxis']['data'][0]['value'] == 1.0000000000000002
    legend = pe.LegendParams(ItemStyleParams=pe.ItemStyleParams(color='inherit', borderWidth='auto'), LineStyleParams=pe.LineStyleParams(width='auto', color='inherit'))
    assert legend.native()['itemStyle']['borderWidth'] == 'auto'
    formatter = pe.FormatterParams(year='{yyyy}', MonthParams=pe.MonthParams(day='{dd}'))
    assert pe.AxisLabelParams(FormatterParams=formatter).native()['formatter'] == {'year': '{yyyy}', 'month': {'day': '{dd}'}}
    with pytest.raises((ValueError, TypeError)):
        pe.FormatterParams(year=42)
    magic = pe.MagicTypeParams(OptionParams=pe.OptionParams(NamedComponentsParams=pe.NamedComponentsParams(names=['line'], ComponentsParams=pe.ComponentsParams(pe.OptionParams(SeriesParams=pe.SeriesParams(type='line', smooth=True))))), title={'line': 'Lines'})
    assert magic.native()['option']['line']['series']['smooth'] is True
    with pytest.raises((ValueError, TypeError)):
        pe.MagicTypeParams(title={'invented': 'No'})
    with pe.Trust(True):
        callback = pe.JS('function(event){return false;}')
        assert pe.EnterFromParams(onclickJS=callback).native()['onclick'] is callback
    with pytest.raises((TypeError, ValueError)):
        pe.SeriesParams(type='graphGL', center=[0, 0])
    with pytest.raises((TypeError, ValueError)):
        pe.ForceAtlas2Params(initLayout='random')
