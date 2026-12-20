"""Focused new public naming/behavior contract; native rendering qualified separately."""
import inspect, typing, keyword
import pytest
import polars as pl
import plotengine as pe
from plotengine._configuration import Configuration, SCHEMA

def data():
    return pl.DataFrame({'month': ['a', 'b'], 'actual': [1.0000000000000002, -0.0], 'plan': [3.0, 4.0]})

def test_complete_explicit_params_and_callback_signatures():
    interface = SCHEMA['public_api']['interface']
    names = [n for n in pe.__all__ if n.endswith('Params')]
    assert len(interface['constructors']) == 238
    assert set(names) == {n[0].upper() + n[1:] + 'Params' for n in interface['constructors']} | {'DisplayParams', 'DisplayBreakpointParams', 'DisplayAspectParams', 'ComponentsParams', 'NamedComponentsParams', 'GuideParams', 'PptxFrameParams', 'SlideExportParams', 'SlideTargetParams', 'DocumentParams', 'DocumentExportParams', 'PDFParams'}
    assert not any((n in pe.__all__ for n in interface['constructors']))
    for native, fields in interface['constructors'].items():
        name = native[0].upper() + native[1:] + 'Params'
        constructor = getattr(pe, name)
        signature = inspect.signature(constructor)
        hints = typing.get_type_hints(constructor.__init__)
        assert set(signature.parameters) == {k + '_' if keyword.iskeyword(k) else k for k in fields}
        assert constructor.__doc__ and name in constructor.__doc__
        for key, field in fields.items():
            hostkey = key + '_' if keyword.iskeyword(key) else key
            assert signature.parameters[hostkey].kind is inspect.Parameter.KEYWORD_ONLY
            if field['kind'] == 'params':
                assert key in pe.__all__ and getattr(pe, key)
            if field['kind'] == 'js':
                assert key.endswith('JS') and 'JS' in str(hints[hostkey])
        assert all((p.kind not in (p.VAR_POSITIONAL, p.VAR_KEYWORD) for p in signature.parameters.values()))

def test_title_params_compose_without_a_second_pathway_and_preserve_values(tmp_path):
    supplied = data()
    assert 'title' not in inspect.signature(pe.Lines).parameters
    chart = pe.Lines(supplied, x='month', y=['actual', 'plan'], TitleParams=pe.TitleParams(text='Revenue', subtext='Supplied comparison', TextStyleParams=pe.TextStyleParams(fontSize=24)), AxisParams=pe.AxisParams(axis='y', name='Value'), LegendParams=pe.LegendParams(show=True), DataZoomParams=pe.DataZoomParams(SliderZoomParams=pe.SliderZoomParams()))
    before = pe.PlotOption(chart)
    assert before['title']['text'] == 'Revenue'
    assert before['title']['textStyle']['fontSize'] == 24
    edited = pe.Update(chart, TitleParams=pe.TitleParams(text='Revised'), SeriesParams=pe.SeriesParams(target=['actual', 'plan'], LineStyleParams=pe.LineStyleParams(width=[2, 4])))
    after = pe.PlotOption(edited)
    assert after['dataset'] == before['dataset']
    assert after['title']['text'] == 'Revised'
    assert pe.PlotOption(chart) == before
    pe.Save(edited, tmp_path / 'chart.json')
    restored = pe.Open(tmp_path / 'chart.json')
    assert pe.PlotOption(restored)['dataset'] == before['dataset']
    with pytest.raises(TypeError, match='ordinary'):
        pe.TitleParams(text=pe.TextStyleParams(fontSize=2))
    with pytest.raises(TypeError, match='matching'):
        pe.Lines(supplied, x='month', y='actual', TitleParams=pe.LegendParams(show=True))

def test_js_names_remain_explicit_mutually_exclusive_and_trusted():
    pe.Trust(True)
    try:
        js = pe.JS('function(p){return p.name;}')
        assert pe.TooltipParams(formatterJS=js).native()['formatter'] == js
        with pytest.raises(ValueError, match='mutually exclusive'):
            pe.TooltipParams(formatter='{b}', formatterJS=js)
        with pytest.raises(TypeError, match='ordinary'):
            pe.TooltipParams(formatter=js)
        with pytest.raises(TypeError, match='requires JS'):
            pe.TooltipParams(formatterJS='function(p){return p.name;}')
    finally:
        pe.Trust(False)
    with pytest.raises(Exception, match='CALLBACK'):
        pe.JS('function(p){return p.name;}')

def test_typed_native_layers_and_role_collision():
    native = pe.NativeChart(SeriesParams=pe.SeriesParams(type='line', data=[1.0, 2.0]), XAxisParams=pe.XAxisParams(type='category', data=['a', 'b']),
    YAxisParams=pe.YAxisParams(type='value'), TitleParams=pe.TitleParams(text='Native'))
    assert pe.PlotOption(native)['title']['text'] == 'Native'
    supplied = pl.DataFrame({'study': ['A', 'B'], 'estimate': [1.0, 2.0], 'lower': [0.5, 1.5], 'upper': [1.5, 2.5]})
    forest = pe.Forest(supplied, label='study', estimate='estimate', lower='lower', upper='upper', LabelParams=pe.LabelParams(fontSize=16))
    assert 'LabelParams' in inspect.signature(pe.Forest).parameters
    assert pe.PlotOption(forest)['series'][0]['data']
    layer = pe.LineLayer(y='plan', LineStyleParams=pe.LineStyleParams(width=3))
    chart = pe.Bars(data(), x='month', y='actual', layers=[layer])
    assert len(pe.PlotOption(chart)['series']) == 2

def test_label_templates_require_encoded_dimensions():
    data = pl.DataFrame({'x': ['A', 'B'], 'y': [1.0000000000000002, -0.0], 'caption': ['First', 'Second']})
    chart = pe.Bars(data=data, x='x', y='y', LabelParams=pe.LabelParams(show=True, formatter='{@y}'))
    with pytest.raises(ValueError, match='unencoded dimension'):
        pe.Update(chart, LabelParams=pe.LabelParams(formatter='{@caption}'))
    with pytest.raises(ValueError, match='unencoded dimension'):
        pe.Bars(data=data, x='x', y='y', LabelParams=pe.LabelParams(formatter='{@[3]}'))
    pe.Update(chart, LabelParams=pe.LabelParams(formatter='{@[1]}'))

def test_native_component_collections_keep_declared_cardinality():
    chart = pe.Lines(data=pl.DataFrame({'x': [1.0, 2.0], 'y': [3.0, 4.0]}), x='x', y='y', DataZoomParams=pe.DataZoomParams(InsideZoomParams=pe.InsideZoomParams(), SliderZoomParams=pe.SliderZoomParams()), TitleParams=pe.TitleParams(ComponentsParams=pe.ComponentsParams(pe.TitleParams(text='First'), pe.TitleParams(text='Second'))))
    option = pe.PlotOption(chart)
    assert [z['type'] for z in option['dataZoom']] == ['inside', 'slider']
    assert [t['text'] for t in option['title']] == ['First', 'Second']

def test_supplied_label_role_defaults_do_not_become_presentation_defaults():
    nodes = pl.DataFrame({'id': ['a', 'b'], 'label': ['First', 'Second']})
    links = pl.DataFrame({'source': ['a'], 'target': ['b'], 'value': [2.0]})
    chart = pe.Network(data=nodes, relationships=links)
    assert pe.PlotOption(chart)['series'][0]['type'] == 'graph'
    assert inspect.signature(pe.Network).parameters['label'].default == 'label'
    assert inspect.signature(pe.Network).parameters['LabelParams'].default is inspect.signature(pe.Network).parameters['TitleParams'].default

def test_axis_selector_routes_only_native_components():
    with pytest.raises(ValueError, match='axis type'):
        pe.AxisParams(axis='legacyMinMaxDontInverse')
    chart = pe.Lines(data=pl.DataFrame({'x': [1.0, 2.0], 'y': [3.0, 4.0]}), x='x', y='y', legacyMinMaxDontInverseAxis=True)
    assert pe.PlotOption(chart)['legacyMinMaxDontInverseAxis'] is True

def test_title_native_contexts_are_not_flattened_aliases():
    data = pl.DataFrame({'x': [1.0, 2.0], 'y': [3.0, 4.0]})
    with pytest.raises(ValueError, match='not applicable'):
        pe.Lines(data=data, x='x', y='y', TitleParams=pe.TitleParams(fontSize=24))
    assert pe.TitleParams(fontSize=24).native() == {'fontSize': 24}
    gauge = pe.Gauge(data=pl.DataFrame({'name': ['Supplied'], 'value': [50.0]}), label='name', value='value', min=0, max=100)
    series = pe.PlotOption(gauge)['series'][0]
    changed = pe.Update(gauge, SeriesParams=pe.SeriesParams(target=series.get('id') or series['name'], TitleParams=pe.TitleParams(fontSize=24)))
    assert pe.PlotOption(changed)['series'][0]['title']['fontSize'] == 24

def test_native_numeric_visualmap_preserves_supplied_schema_and_refuses_ineffective_update(tmp_path):
    import struct
    supplied = pl.DataFrame({'score': [10.0, 50.0, 90.0], 'x': [1.0, 2.0, 3.0], 'y': [-0.0, 1.0000000000000002, 4.0]})
    mapping = pe.VisualMapParams(dimension=0, min=0, max=100, InRangeParams=pe.InRangeParams(symbolSize=[6, 24], color=['#223344', '#FFB454']))
    chart = pe.Points(data=supplied, x='x', y='y', VisualMapParams=mapping)
    option = pe.PlotOption(chart)
    assert option['dataset'][0]['dimensions'] == supplied.columns
    assert option['series'][0]['encode'] == {'x': 'x', 'y': 'y'}
    for name in supplied.columns:
        assert [struct.pack('>d', v) for v in option['dataset'][0]['source'][name]] == [struct.pack('>d', v) for v in supplied[name]]
    updated = pe.Update(chart, VisualMapParams=pe.VisualMapParams(dimension=0, max=120))
    assert pe.PlotOption(updated)['dataset'] == option['dataset']
    path = tmp_path / 'visual.json'
    pe.Save(updated, path)
    assert pe.PlotOption(pe.Open(path)) == pe.PlotOption(updated)
    ordinary = pe.Points(data=supplied, x='x', y='y')
    with pytest.raises(ValueError, match='unencoded dimension'):
        pe.Update(ordinary, VisualMapParams=pe.VisualMapParams(dimension=2))
    with pytest.raises(ValueError, match='native integer'):
        pe.Points(data=supplied, x='x', y='y', VisualMapParams=pe.VisualMapParams(dimension=0.5))
    with pytest.raises(ValueError, match='unencoded dimension'):
        pe.Points(data=supplied, x='x', y='y', VisualMapParams=pe.VisualMapParams(dimension=3))

def test_series_params_omitted_target_applies_all_without_guessing_identity():
    chart = pe.Lines(data(), x='month', y=['actual', 'plan'], SeriesParams=pe.SeriesParams(LineStyleParams=pe.LineStyleParams(width=3)))
    before = pe.PlotOption(chart)
    assert all((s['lineStyle']['width'] == 3 for s in before['series']))
    changed = pe.Update(chart, SeriesParams=pe.SeriesParams(LineStyleParams=pe.LineStyleParams(width=5)))
    assert all((s['lineStyle']['width'] == 5 for s in pe.PlotOption(changed)['series']))
    assert pe.PlotOption(changed)['dataset'] == before['dataset']
    assert [s['id'] for s in pe.PlotOption(changed)['series']] == [s['id'] for s in before['series']]
    with pytest.raises(ValueError, match='explicit multiple'):
        pe.Update(chart, SeriesParams=pe.SeriesParams(LineStyleParams=pe.LineStyleParams(width=pe.perTarget([2, 4]))))

def test_group_display_labels_do_not_rewrite_authored_titles():
    supplied = pl.DataFrame({'x': [1.0, 2.0], 'y': [3.0, 4.0], 'g': ['A', 'B']})
    board = pe.Lines(data=supplied, x='x', y='y', group='g', DisplayParams=pe.DisplayParams(type='grid'), TitleParams=pe.TitleParams(text='Supplied'))
    assert [pe.PlotOption(c)['title']['text'] for c in board.charts] == ['Supplied', 'Supplied']
    assert board.partitioned and board.titles == ['A', 'B']

def test_supplied_label_columns_have_a_native_template_route(tmp_path):
    data = pl.DataFrame({'caption': ['First', 'Second'], 'x': [1.0, 2.0], 'y': [-0.0, 1.0000000000000002]})
    chart = pe.Points(data=data, x='x', y='y', LabelParams=pe.LabelParams(show=True, formatter='{@caption}'))
    option = pe.PlotOption(chart)
    assert option['dataset'][0]['source']['caption'] == ['First', 'Second']
    assert option['series'][0]['label']['formatter'] == '{@caption}'
    path = tmp_path / 'labels.json'
    pe.Save(chart, path)
    assert pe.PlotOption(pe.Open(path)) == option
    positioned = pe.Points(data=data, x='x', y='y', LabelParams=pe.LabelParams(formatter='{@[0]}'))
    assert pe.PlotOption(positioned)['dataset'][0]['dimensions'] == data.columns
    with pytest.raises(Exception):
        pe.Points(data=data, x='x', y='y', LabelParams=pe.LabelParams(formatter='{@missing}'))

def test_named_target_label_columns_preserve_native_overrides_and_clearing(tmp_path):
    supplied = data().with_columns(pl.Series('caption', ['First', 'Second']))
    chart = pe.Lines(supplied, x='month', y=['actual', 'plan'], SeriesParams=pe.SeriesParams(target=['actual', 'plan'], LabelParams=pe.LabelParams(show=True, formatter=pe.perTarget({'actual': '{@caption}'}), color='#FF00AA', fontSize=23)))
    before = pe.PlotOption(chart)
    assert before['series'][0]['label']['formatter'] == '{@caption}'
    assert all((s['label']['color'] == '#FF00AA' and s['label']['fontSize'] == 23 for s in before['series']))
    changed = pe.Update(chart, SeriesParams=pe.SeriesParams(target='actual', LabelParams=pe.LabelParams(fontSize=None)))
    assert pe.PlotOption(changed)['series'][0]['label']['fontSize'] is None
    assert pe.PlotOption(changed)['series'][1] == before['series'][1]
    path = tmp_path / 'labels-native.json'
    pe.Save(changed, path)
    assert pe.PlotOption(pe.Open(path)) == pe.PlotOption(changed)

def test_main_label_transport_does_not_borrow_independent_mark_data():
    from plotengine.charts import _native_label_dimensions
    option = {'series': [{'label': {'formatter': '{@main}'}, 'markPoint': {'label': {'formatter': '{@annotation}'}, 'data': [{'value': 1}]}}]}
    assert _native_label_dimensions(option) == (['main'], False)

def test_typed_layers_transport_their_declared_label_columns(tmp_path):
    supplied = data().with_columns(pl.Series('caption', ['First', 'Second']))
    chart = pe.Lines(supplied, x='month', y='actual', layers=[pe.ScatterLayer(y='plan', LabelParams=pe.LabelParams(show=True, formatter='{@caption}'))])
    option = pe.PlotOption(chart)
    assert option['dataset'][0]['source']['caption'] == ['First', 'Second']
    assert option['series'][1]['label']['formatter'] == '{@caption}'
    path = tmp_path / 'layer-labels.json'
    pe.Save(chart, path)
    assert pe.PlotOption(pe.Open(path)) == option
