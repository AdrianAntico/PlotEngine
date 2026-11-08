"""Product regressions from measured default-presentation failures."""
import math
import inspect
import pytest
import polars as pl
import plotengine as pe

def test_layer_style_is_local_when_observation_column_is_shared(tmp_path):
    data = pl.DataFrame({'x': ['Jan', 'Feb', 'Mar'], 'amount': [10.0, 20.0, 15.0]})
    c = pe.Bars(data, x='x', y='amount', layers=[pe.LineLayer(y='amount', name='amount line', LineStyleParams=pe.LineStyleParams(width=40))])
    assert 'lineStyle' not in c._option['series'][0]
    assert c._option['series'][1]['lineStyle']['width'] == 40
    with pytest.raises(ValueError, match='not applicable to bar'):
        pe.Update(c, SeriesParams=pe.SeriesParams(target='amount', LineStyleParams=pe.LineStyleParams(width=4)))
    edited = pe.Update(c, SeriesParams=pe.SeriesParams(target='amount line', LineStyleParams=pe.LineStyleParams(width=4)))
    pe.Save(edited, tmp_path / 'chart.json')
    reopened = pe.Open(tmp_path / 'chart.json')
    assert 'lineStyle' not in reopened._option['series'][0]
    assert reopened._option['series'][1]['lineStyle']['width'] == 4
    assert reopened._datasets['data'].equals(data)

def test_matrix_auto_height_windows_preserve_all_supplied_cells():
    d = pl.DataFrame({'x': [f'C{x}' for y in range(150) for x in range(200)], 'y': [f'R{y}' for y in range(150) for x in range(200)], 'value': [float(y * 200 + x) for y in range(150) for x in range(200)]})
    c = pe.Heatmap(d, x='x', y='y', value='value')
    assert c.height == 760
    assert len(c._option['series'][0]['data']) == 30000
    assert {z['id'] for z in c._option['dataZoom']} == {'vi-category-x-inside', 'vi-category-x-slider', 'vi-category-y-inside', 'vi-category-y-slider'}
    assert all((z['filterMode'] == 'none' for z in c._option['dataZoom']))
    assert c._datasets['data'].equals(d)
    explicit = pe.Heatmap(d, x='x', y='y', value='value', height=520, GridParams=pe.GridParams(top=90))
    assert explicit.height == 520 and explicit._option['grid']['top'] == 90
    assert explicit._option['grid']['viLayoutOwned'] is True

def test_density_native_curve_and_explicit_straight_line():
    d = pl.DataFrame({'x': [0.0, 1.0, 2.0, 3.0, 4.0], 'density': [0.0, 0.5, None, 0.3, 0.0]})
    c = pe.Distribution(d, x='x', y='density', kind='density')
    s = c._option['series'][0]
    assert s['smooth'] is True and s['smoothMonotone'] == 'x'
    assert not s.get('connectNulls', False)
    assert c._datasets['data'].equals(d)
    straight = pe.Distribution(d, x='x', y='density', kind='density', SeriesParams=pe.SeriesParams(smooth=False))
    assert straight._option['series'][0]['smooth'] is False

@pytest.mark.parametrize('bad', [float('nan'), float('inf'), -float('inf')])
def test_nonfinite_observations_refuse_without_becoming_gaps(bad):
    with pytest.raises(ValueError, match='VI_NONFINITE'):
        pe.Lines(pl.DataFrame({'x': [0.0, 1.0], 'y': [1.0, bad]}), x='x', y='y')
    gap = pe.Lines(pl.DataFrame({'x': [0.0, 1.0], 'y': [1.0, None]}), x='x', y='y')
    assert gap._option['dataset'][0]['source']['y'] == [1.0, None]

def test_public_persistence_help_explains_the_actual_boundary():
    assert 'Snapshot' in inspect.getdoc(pe.Save)
    assert 'index.html' in inspect.getdoc(pe.Export)

def test_theme_update_does_not_treat_generated_axis_paint_as_authored():
    d = pl.DataFrame({'x': ['a', 'b'], 'y': [1.0, 2.0]})
    dark = pe.Lines(d, x='x', y='y')
    light = pe.Update(dark, theme='editorial')
    fresh = pe.Lines(d, x='x', y='y', theme='editorial')
    axes = lambda c: c._option['yAxis'][0] if isinstance(c._option['yAxis'], list) else c._option['yAxis']
    assert axes(light)['axisLabel']['color'] == axes(fresh)['axisLabel']['color']
    assert axes(light)['nameTextStyle']['color'] == axes(fresh)['nameTextStyle']['color']
    authored = pe.Lines(d, x='x', y='y', AxisParams=pe.AxisParams(YAxisParams=pe.YAxisParams(AxisLabelParams=pe.AxisLabelParams(color='#123456'))))
    assert axes(pe.Update(authored, theme='editorial'))['axisLabel']['color'] == '#123456'

def test_supplied_scene_default_boxes_fit_coordinate_scale_without_moving_nodes():
    d = pl.DataFrame({'id': ['a', 'b', 'c'], 'label': ['Alpha', 'Beta', 'Gamma'], 'x': [0.0, 1.0, 2.0], 'y': [0.0, 0.0, 1.0]})
    links = pl.DataFrame({'source': ['a', 'b'], 'target': ['b', 'c']})
    c = pe.Scene(d, links, layout='supplied')
    nodes = next((x for x in c._option['series'] if x['name'] == 'Nodes'))['data']
    assert [r['value'][:2] for r in nodes] == [[0.0, 0.0], [1.0, 0.0], [2.0, 1.0]]
    assert all((r['value'][2] < 1 and r['value'][3] < 1 for r in nodes))
    assert c._datasets['nodes'].equals(d)

def test_invalid_line_width_guidance_includes_numeric_alternative():
    with pytest.raises(ValueError, match='finite number'):
        pe.LineStyleParams(width='thick')
    assert pe.LineStyleParams(width=2.5).native()['width'] == 2.5

def test_generated_family_header_yields_to_explicit_native_geometry():
    d = pl.DataFrame({'stage': ['A', 'B'], 'value': [10.0, 5.0]})
    c = pe.Funnel(d, label='stage', value='value')
    assert c._option['series'][0]['viHeaderAuto'] is True
    own = pe.Update(c, SeriesParams=pe.SeriesParams(top=155))
    assert own._option['series'][0]['viHeaderAuto'] is False
    assert own._option['series'][0]['top'] == 155

def test_hierarchy_label_paper_plate_respects_native_override():
    d = pl.DataFrame({'id': ['root', 'a', 'b'], 'parent': [None, 'root', 'root'], 'value': [10.0, 6.0, 4.0]})
    c = pe.Sunburst(d, roots=['root'])
    assert c._option['series'][0]['label']['backgroundColor'] == c._option['backgroundColor']
    assert c.height == 520
    assert pe.Sunburst(d, roots=['root'], height=420).height == 420
    own = pe.Update(c, LabelParams=pe.LabelParams(color='#123456', backgroundColor='#ffffff'))
    assert own._option['series'][0]['label']['color'] == '#123456'
    assert own._option['series'][0]['label']['backgroundColor'] == '#ffffff'

def test_density_default_does_not_smooth_unsorted_or_repeated_coordinates():
    for xs in ([0.0, 2.0, 1.0, 3.0], [0.0, 1.0, 1.0, 2.0]):
        d = pl.DataFrame({'x': xs, 'density': [0.0, 0.5, 0.25, 0.0]})
        c = pe.Distribution(d, x='x', y='density', kind='density')
        assert c._option['series'][0]['smooth'] is False
        assert c._datasets['data'].equals(d)

def test_heatmap_readings_use_theme_paper_and_explicit_labels_win(tmp_path):
    d = pl.DataFrame({'x': ['A', 'B'], 'y': ['row', 'row'], 'v': [44.0, 58.0]})
    for theme in ('nocturne', 'editorial'):
        c = pe.Heatmap(d, x='x', y='y', value='v', theme=theme)
        o = pe.PlotOption(c)
        label = o['series'][0]['label']
        assert label['backgroundColor'] == o['backgroundColor']
        assert label['color'] == o['textStyle']['color']
        own = pe.Update(c, LabelParams=pe.LabelParams(color='#123456', backgroundColor='#ffffff', padding=0))
        a = pe.PlotOption(own)['series'][0]['label']
        assert a['color'] == '#123456' and a['backgroundColor'] == '#ffffff' and (a['padding'] == 0)
        path = tmp_path / (theme + '.json')
        pe.Save(own, path)
        assert pe.PlotOption(pe.Open(path)) == pe.PlotOption(own)
        assert own.data().equals(d)

def test_authored_category_windows_replay_without_generic_slider_reposition(tmp_path):
    d = pl.DataFrame({'x': ['A', 'B', 'A', 'B'], 'y': ['r1', 'r1', 'r2', 'r2'], 'v': [-0.0, 1.0000000000000002, 3.0, 4.0]})
    c = pe.Heatmap(d, x='x', y='y', value='v')
    q = pe.Update(c, DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(id='vi-category-x-inside', startValue=1, endValue=1),
        SliderZoomParams=pe.SliderZoomParams(id='vi-category-x-slider', startValue=1, endValue=1),
        ComponentsParams=pe.ComponentsParams(
            pe.InsideZoomParams(id='vi-category-y-inside', startValue=1, endValue=1),
            pe.SliderZoomParams(id='vi-category-y-slider', startValue=1, endValue=1),
        ),
    ))
    path = tmp_path / 'window.json'
    pe.Save(q, path)
    r = pe.Open(path)
    assert pe.PlotOption(r) == pe.PlotOption(q) and r.data().equals(d)
    assert pe.PlotOption(q)['grid']['viCategoryAuto'] is False
    own = pe.Update(c, DataZoomParams=pe.DataZoomParams(SliderZoomParams=pe.SliderZoomParams(id='vi-category-y-slider', startValue=1, endValue=1, top=160, bottom=80, show=True)))
    assert next((z for z in pe.PlotOption(own)['dataZoom'] if z['id'] == 'vi-category-y-slider'))['top'] == 160

def test_treemap_ink_does_not_cover_native_tile_rectangles(tmp_path):
    d = pl.DataFrame({'id': ['root', 'a', 'b'], 'parent': [None, 'root', 'root'], 'value': [10.0, 6.0, 4.0]})
    c = pe.Treemap(d, roots=['root'])
    label = c._option['series'][0]['label']
    assert 'backgroundColor' not in label
    assert label['textBorderWidth'] == 3
    assert label['textBorderColor'] == c._option['backgroundColor']
    own = pe.Update(c, LabelParams=pe.LabelParams(backgroundColor='#123456', textBorderWidth=0))
    assert own._option['series'][0]['label']['backgroundColor'] == '#123456'
    pe.Save(c, tmp_path / 'tree.json')
    r = pe.Open(tmp_path / 'tree.json')
    assert r._option == c._option and r._datasets['data'].equals(d)

def test_gauge_supplied_name_uses_theme_ink():
    d = pl.DataFrame({'name': ['Supplied'], 'value': [72.0]})
    c = pe.Gauge(d, label='name', value='value', min=0, max=100)
    assert c._option['series'][0]['title']['color'] == c._option['series'][0]['detail']['color']
