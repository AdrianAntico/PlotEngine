"""slides/1.1 fields: explicit editability, and the upgraded families."""
import zipfile

import polars as pl
import pytest
from lxml import etree
from pptx import Presentation

import plotengine as pe
from plotengine.advanced import Pie as PieEngine
from plotengine.charts import Points as ColorPoints
from plotengine.slides import SlideCapabilities, SlideExportParams, SlidesError

CHART = '{http://schemas.openxmlformats.org/drawingml/2006/chart}'
PML = '{http://schemas.openxmlformats.org/presentationml/2006/main}'


def _png(path):
    from PIL import Image
    Image.new('RGB', (8, 8), (20, 40, 80)).save(path)


def _export(chart, path):
    return pe.Export(chart, path, format='pptx', overwrite=True)


def _slide(path):
    return zipfile.ZipFile(path).read('ppt/slides/slide1.xml')


def _chart_xml(path):
    presentation = Presentation(str(path))
    shape = next(item for item in presentation.slides[0].shapes if getattr(item, 'has_chart', False))
    return shape.chart._element


def test_capabilities_cover_every_family_kind_and_layer():
    rows = SlideCapabilities()
    discovered = set(pe.Discover()['families'])
    assert discovered <= {row['family'] for row in rows}
    for name in (
        'LineLayer', 'AreaLayer', 'BarLayer', 'ScatterLayer', 'BoxplotLayer',
        'CandlestickLayer', 'EffectScatterLayer', 'Display', 'PlotOption',
    ):
        assert any(row['family'] == name for row in rows)
    kinds = {(row['family'], row['kind']) for row in rows}
    for kind in ('density', 'histogram', 'qq', 'ridge', 'violin'):
        assert ('Distribution', kind) in kinds
    for kind in ('residuals', 'calibration', 'roc'):
        assert ('Diagnostics', kind) in kinds
    assert ('Pie', 'rose') in kinds
    classes = {row['editability_class'] for row in rows}
    assert classes <= {'native-chart', 'editable-shapes', 'fallback-picture'}
    for row in rows:
        assert set(row) == {'family', 'kind', 'editability_class', 'representation', 'fallback_kind', 'reason', 'conditions'}
        if row['editability_class'] == 'fallback-picture':
            assert row['fallback_kind'] in ('necessary', 'unsupported-by-format')
            assert row['reason']
        else:
            assert row['fallback_kind'] is None
    assert SlideCapabilities(family='Candles')[0]['editability_class'] == 'native-chart'
    assert SlideCapabilities(family='Heatmap')[0]['conditions']
    with pytest.raises(SlidesError, match='SLIDES_UNSUPPORTED'):
        SlideCapabilities(family='NotAFamily')


def test_candles_are_a_stock_chart_with_exact_values(tmp_path):
    chart = pe.Candles(pl.DataFrame({
        'd': ['a', 'b'],
        'open': [10.0, 10.5],
        'close': [10.5, -0.0],
        'low': [9.5, -0.0],
        'high': [11.0, 10.75],
    }), x='d')
    manifest = _export(chart, tmp_path / 'candles.pptx')
    assert manifest['objects'][0]['editability_class'] == 'native-chart'
    assert manifest['objects'][0]['pptx_type'] == 'STOCK'
    assert manifest['objects'][0]['kind'] == 'chart'
    root = _chart_xml(tmp_path / 'candles.pptx')
    assert root.find('.//' + CHART + 'stockChart') is not None
    assert root.find('.//' + CHART + 'hiLowLines') is not None
    assert root.find('.//' + CHART + 'upDownBars') is not None
    assert root.find('.//' + CHART + 'lineChart') is None
    assert '-0.0' in [node.text for node in root.findall('.//' + CHART + 'v')]
    assert manifest['numeric']['signed_zero'] >= 1


def test_forest_intervals_stay_on_editable_shapes(tmp_path):
    chart = pe.Forest(pl.DataFrame({
        'lab': ['A', 'B'],
        'est': [1.0, 0.30000000000000004],
        'lo': [0.5, -0.0],
        'hi': [1.5, 0.8],
    }), label='lab', estimate='est', lower='lo', upper='hi', reference=0.0)
    manifest = _export(chart, tmp_path / 'forest.pptx')
    assert manifest['editability'] == 'native'
    assert manifest['objects'][0]['editability_class'] == 'editable-shapes'
    assert all(item['kind'] != 'chart' for item in manifest['objects'])
    text = _slide(tmp_path / 'forest.pptx').decode()
    assert '0.30000000000000004' in text and '-0.0' in text
    assert ':forest:' in text and 'reference' in text
    assert manifest['numeric']['signed_zero'] >= 1


def test_heatmap_table_keeps_exact_text_and_signed_zero(tmp_path):
    chart = pe.Heatmap(pl.DataFrame({
        'x': ['Mon', 'Tue', 'Mon'],
        'y': ['A', 'A', 'B'],
        'v': [0.1, -0.0, 0.30000000000000004],
    }), x='x', y='y', value='v')
    manifest = pe.Export(chart, tmp_path / 'heat.pptx', format='pptx', overwrite=True, SlideExportParams=SlideExportParams(values='exact'))
    assert manifest['editability'] == 'native'
    assert any(item['editability_class'] == 'editable-shapes' and item['kind'] == 'table' for item in manifest['objects'])
    assert all(item['kind'] != 'chart' for item in manifest['objects'])
    text = _slide(tmp_path / 'heat.pptx').decode()
    assert '-0.0' in text and '0.30000000000000004' in text and 'a:tbl' in text


def test_boxes_rose_and_funnel_are_shapes_not_charts(tmp_path):
    boxes = pe.Boxes(pl.DataFrame({
        'label': ['g1'], 'lower': [1.0], 'q1': [2.0], 'median': [3.0], 'q3': [4.0], 'upper': [5.0],
    }), label='label', lower='lower', q1='q1', median='median', q3='q3', upper='upper')
    rose = PieEngine(data=pl.DataFrame({'lab': ['A', 'B'], 'v': [1.0, 4.0]}), label='lab', value='v', rose='radius')
    funnel = pe.Funnel(pl.DataFrame({'lab': ['a', 'b'], 'v': [3.0, 1.0]}), label='lab', value='v')
    for name, chart, token in (('boxes', boxes, ':box:'), ('rose', rose, ':rose:'), ('funnel', funnel, ':funnel:')):
        manifest = _export(chart, tmp_path / (name + '.pptx'))
        assert manifest['editability'] == 'native'
        assert manifest['objects'][0]['editability_class'] == 'editable-shapes'
        text = _slide(tmp_path / (name + '.pptx')).decode()
        assert token in text
        assert 'c:chart' not in text


def test_combo_step_residuals_and_effect_scatter(tmp_path):
    combo = pe.Lines(pl.DataFrame({'month': ['Jan', 'Feb'], 'a': [1.0, 2.0], 'b': [3.0, 4.0]}), x='month', y='a', layers=[pe.BarLayer(y='b')])
    manifest = _export(combo, tmp_path / 'combo.pptx')
    assert manifest['objects'][0]['pptx_type'] == 'COMBO_COLUMN_LINE'
    root = _chart_xml(tmp_path / 'combo.pptx')
    assert root.find('.//' + CHART + 'barChart') is not None
    assert root.find('.//' + CHART + 'lineChart') is not None
    stepped = pe.Lines(pl.DataFrame({'x': [0.0, 1.0, 3.0], 'y': [1.0, 4.0, 2.0]}), x='x', y='y', step='middle')
    manifest = _export(stepped, tmp_path / 'step.pptx')
    assert 'derived step vertices' in manifest['not_represented']
    assert manifest['objects'][0]['editability_class'] == 'native-chart'
    residuals = pe.Diagnostics(pl.DataFrame({'x': [0.0, 1.0], 'y': [-1.0, 1.0]}), x='x', y='y', kind='residuals')
    manifest = _export(residuals, tmp_path / 'resid.pptx')
    titles = [''.join(node.itertext()) for node in _chart_xml(tmp_path / 'resid.pptx').findall('.//' + CHART + 'ser/' + CHART + 'tx')]
    assert any('reference:origin' in title for title in titles)
    effect = pe.EffectScatter(pl.DataFrame({'x': [1.0, -0.0], 'y': [2.0, 3.0]}), x='x', y='y')
    manifest = _export(effect, tmp_path / 'effect.pptx')
    assert manifest['objects'][0]['editability_class'] == 'native-chart'
    assert 'ripple animation' in manifest['not_represented']
    assert manifest['numeric']['signed_zero'] == 1


def test_colour_scale_scatter_keeps_values_and_drops_the_legend(tmp_path):
    chart = ColorPoints(pl.DataFrame({'x': [1.0, 2.0], 'y': [3.0, 4.0], 'c': [0.0, 1.0]}), x='x', y='y', color_by='c')
    manifest = _export(chart, tmp_path / 'color.pptx')
    assert manifest['objects'][0]['editability_class'] == 'native-chart'
    assert any('colour legend' in note or 'color' in note for note in manifest['not_represented'])
    root = _chart_xml(tmp_path / 'color.pptx')
    assert '1.0' in [node.text for node in root.findall('.//' + CHART + 'v')]


def test_picture_fallbacks_are_never_called_editable(tmp_path):
    _png(tmp_path / 'chart.png')
    options = SlideExportParams(picture=str(tmp_path / 'chart.png'))
    sankey = pe.Sankey(pl.DataFrame({'source': ['a'], 'target': ['b'], 'value': [1.0]}))
    manifest = pe.Export(sankey, tmp_path / 'sankey.pptx', format='pptx', SlideExportParams=options)
    picture = manifest['objects'][0]
    assert picture['editability'] == 'fallback-picture'
    assert picture['editability_class'] == 'fallback-picture'
    assert picture['fallback_kind'] == 'necessary'
    assert picture['editability_class'] not in ('native-chart', 'editable-shapes')
    assert 'sankey' in picture['fallback_reason']
    assert 'layout is computed by ECharts at render time' in picture['fallback_reason']
    surface = pe.SurfaceViews(pl.DataFrame({'x': [0.0, 1.0, 0.0, 1.0], 'y': [0.0, 0.0, 1.0, 1.0], 'z': [1.0, 2.0, 3.0, 4.0]}), x='x', y='y', z='z')
    manifest = pe.Export(surface, tmp_path / 'surface.pptx', format='pptx', SlideExportParams=options)
    assert '3D surface' in manifest['objects'][0]['fallback_reason']
    assert manifest['objects'][0]['fallback_kind'] == 'necessary'


def test_calendar_polar_parallel_ternary_vectors_and_gauge(tmp_path):
    calendar = pe.Calendar(pl.DataFrame({'day': ['2024-01-01', '2024-01-03'], 'v': [2.0, None]}), date='day', value='v')
    manifest = _export(calendar, tmp_path / 'calendar.pptx')
    assert manifest['numeric']['missing'] >= 1
    assert any(item['kind'] == 'table' for item in manifest['objects'])
    polar = pe.PolarBars(pl.DataFrame({'a': [0.0, 90.0], 'r': [1.0, 2.0]}), angle='a', radius='r')
    manifest = _export(polar, tmp_path / 'polar.pptx')
    assert b'blockArc' in _slide(tmp_path / 'polar.pptx')
    parallel = pe.Parallel(pl.DataFrame({'u': [1.0, 2.0], 'v': [3.0, 4.0]}), variables=['u', 'v'])
    ternary = pe.Ternary(pl.DataFrame({'a': [0.2], 'b': [0.3], 'c': [0.5]}), a='a', b='b', c='c')
    vectors = pe.Vectors(pl.DataFrame({'x': [0.0], 'y': [0.0], 'xend': [1.0], 'yend': [1.0]}), x='x', y='y', xend='xend', yend='yend')
    gauge = pe.Gauge(pl.DataFrame({'v': [0.4]}), value='v', min=0, max=1)
    for chart in (parallel, ternary, vectors, gauge):
        manifest = _export(chart, tmp_path / (chart._recipe['family'] + '.pptx'))
        assert manifest['editability'] == 'native'
        assert manifest['objects'][0]['editability_class'] == 'editable-shapes'
        assert manifest['objects'][0]['kind'] != 'chart'
