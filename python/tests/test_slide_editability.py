"""slides/1.1 fields: explicit editability, and the upgraded families."""
import json
import subprocess
import zipfile
from pathlib import Path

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


def test_boxes_rose_and_funnel_keep_supplied_values(tmp_path):
    boxes = pe.Boxes(pl.DataFrame({
        'label': ['g1'], 'lower': [1.0], 'q1': [2.0], 'median': [3.0], 'q3': [4.0], 'upper': [5.0],
    }), label='label', lower='lower', q1='q1', median='median', q3='q3', upper='upper',
       outliers=pl.DataFrame({'label': ['g1'], 'value': [6.5]}))
    rose = PieEngine(data=pl.DataFrame({'lab': ['A', 'B'], 'v': [1.0, 4.0]}), label='lab', value='v', rose='radius')
    for name, chart in (('boxes', boxes), ('rose', rose)):
        manifest = _export(chart, tmp_path / (name + '.pptx'))
        assert manifest['contract'] == 'slides/1.1'
        assert manifest['editability'] == 'native'
        assert manifest['numeric']['workbook_exact'] is False
        assert manifest['objects'][0]['editability_class'] == 'editable-shapes'
    from slides_conformance import _assert_box_geometry, _assert_rose_wedges, _slide_shapes
    from plotengine.slides import PptxFrameParams, SLIDE_HEIGHT, SLIDE_MARGIN, SLIDE_WIDTH
    default = PptxFrameParams(SLIDE_MARGIN, SLIDE_MARGIN, SLIDE_WIDTH - 2 * SLIDE_MARGIN, SLIDE_HEIGHT - 2 * SLIDE_MARGIN)
    _assert_box_geometry(tmp_path / 'boxes.pptx', default, lower=1.0, q1=2.0, median=3.0, q3=4.0, upper=5.0, outlier=6.5)
    _assert_rose_wedges(tmp_path / 'rose.pptx', {'A': 1.0, 'B': 4.0})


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
    assert manifest['objects'][0]['pptx_type'] == 'XY_SCATTER'
    assert 'ripple animation' in manifest['not_represented']
    assert manifest['numeric']['signed_zero'] == 1
    _assert_marker_scatter(tmp_path / 'effect.pptx')


def _assert_marker_scatter(path):
    """The placed chart is XY_SCATTER, not a name that only starts with it.

    Setting the series line color rewrites the chart to XY_SCATTER_LINES (74).
    The marker fill does not. This assertion fails on that line-color path.
    """
    presentation = Presentation(str(path))
    shape = next(item for item in presentation.slides[0].shapes if getattr(item, 'has_chart', False))
    assert str(shape.chart.chart_type) == 'XY_SCATTER (-4169)'
    root = shape.chart._element
    assert root.find('.//' + CHART + 'ser/' + CHART + 'spPr/' + DRAW + 'ln/' + DRAW + 'solidFill') is None
    assert root.find('.//' + CHART + 'marker/' + CHART + 'spPr/' + DRAW + 'solidFill') is not None


DRAW = '{http://schemas.openxmlformats.org/drawingml/2006/main}'


def test_marker_scatter_keeps_the_admitted_chart_type(tmp_path):
    points = pe.Points(pl.DataFrame({'x': [1.0, 2.0], 'y': [4.0, 6.0]}), x='x', y='y')
    manifest = _export(points, tmp_path / 'points.pptx')
    assert manifest['objects'][0]['pptx_type'] == 'XY_SCATTER'
    _assert_marker_scatter(tmp_path / 'points.pptx')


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
    assert 'Office has no sankey chart' in picture['fallback_reason']
    surface = pe.SurfaceViews(pl.DataFrame({'x': [0.0, 1.0, 0.0, 1.0], 'y': [0.0, 0.0, 1.0, 1.0], 'z': [1.0, 2.0, 3.0, 4.0]}), x='x', y='y', z='z')
    manifest = pe.Export(surface, tmp_path / 'surface.pptx', format='pptx', SlideExportParams=options)
    assert 'surfaceChart' in manifest['objects'][0]['fallback_reason']
    assert manifest['objects'][0]['fallback_kind'] == 'necessary'


def _span(guides):
    return (guides['adj2'] - guides['adj1']) / 60000.0 % 360.0


def test_calendar_polar_parallel_ternary_vectors_and_gauge(tmp_path):
    from slides_conformance import _slide_shapes
    calendar = pe.Calendar(pl.DataFrame({'day': ['2024-01-01', '2024-01-03'], 'v': [2.0, None]}), date='day', value='v')
    manifest = _export(calendar, tmp_path / 'calendar.pptx')
    assert manifest['numeric']['missing'] >= 1
    assert manifest['numeric']['workbook_exact'] is False
    assert any(item['kind'] == 'table' for item in manifest['objects'])
    polar = pe.PolarBars(pl.DataFrame({'a': [0.0, 90.0], 'r': [1.0, 2.0]}), angle='a', radius='r')
    manifest = _export(polar, tmp_path / 'polar.pptx')
    bars = {name: item for name, item in _slide_shapes(tmp_path / 'polar.pptx').items() if ':polar-bar:' in name}
    assert len(bars) == 2
    described = ' '.join(item['descr'] for item in bars.values())
    assert 'angle=0.0' in described and 'radius=1.0' in described
    assert 'angle=90.0' in described and 'radius=2.0' in described
    assert all(abs(_span(item['guides']) - 72.0) < 1e-6 for item in bars.values())
    sizes = sorted(item['cx'] for item in bars.values())
    assert abs(sizes[1] - 2 * sizes[0]) <= 2
    parallel = pe.Parallel(pl.DataFrame({'u': [1.0, 2.0], 'v': [3.0, 4.0]}), variables=['u', 'v'])
    ternary = pe.Ternary(pl.DataFrame({'a': [0.2], 'b': [0.3], 'c': [0.5]}), a='a', b='b', c='c')
    vectors = pe.Vectors(pl.DataFrame({'x': [0.0], 'y': [0.0], 'xend': [1.0], 'yend': [1.0]}), x='x', y='y', xend='xend', yend='yend')
    gauge = pe.Gauge(pl.DataFrame({'v': [0.4]}), value='v', min=0, max=1)
    paths = {}
    for chart in (parallel, ternary, vectors, gauge):
        path = tmp_path / (chart._recipe['family'] + '.pptx')
        manifest = _export(chart, path)
        paths[chart._recipe['family']] = path
        assert manifest['contract'] == 'slides/1.1'
        assert manifest['editability'] == 'native'
        assert manifest['numeric']['workbook_exact'] is False
        assert manifest['objects'][0]['editability_class'] == 'editable-shapes'
        assert manifest['objects'][0]['kind'] != 'chart'
    rows = [item['descr'] for name, item in _slide_shapes(paths['Parallel']).items() if name.endswith(':parallel-row:0') or ':parallel-row:' in name]
    assert any('u=1.0' in text and 'v=3.0' in text for text in rows)
    assert any('u=2.0' in text and 'v=4.0' in text for text in rows)
    point = next(item for name, item in _slide_shapes(paths['Ternary']).items() if ':ternary-point:' in name)
    assert 'a=0.2' in point['descr'] and 'b=0.3' in point['descr'] and 'c=0.5' in point['descr']
    vector = next(item for name, item in _slide_shapes(paths['Vectors']).items() if ':vector:' in name)
    assert vector['descr'] == 'x=0.0; y=0.0; xend=1.0; yend=1.0'
    gauges = _slide_shapes(paths['Gauge'])
    value = next(item for name, item in gauges.items() if name.endswith(':value'))
    assert 'value=0.4' in value['descr'] and 'min=0' in value['descr'] and 'max=1' in value['descr']
    assert abs(_span(value['guides']) - 96.0) < 1e-6
    track = next(item for name, item in gauges.items() if name.endswith(':track'))
    assert abs(_span(track['guides']) - 240.0) < 1e-6
    assert '>0.4<' in zipfile.ZipFile(paths['Gauge']).read('ppt/slides/slide1.xml').decode()


def test_libreoffice_24_and_25_keep_box_and_rose(tmp_path):
    binaries = {
        '24.2.7.2': Path('/opt/libreoffice24.2/program/soffice'),
        '25.2.7.2': Path('/opt/libreoffice25.2/program/soffice'),
    }
    if any(not path.is_file() for path in binaries.values()):
        pytest.skip('LibreOffice 24.2 and 25.2 are not both installed')
    from slides_conformance import _assert_box_geometry, _assert_rose_wedges
    from plotengine.slides import PptxFrameParams
    frame = PptxFrameParams(400000, 400000, 10000000, 5000000)
    boxes = pe.Boxes(
        pl.DataFrame({'label': ['g1'], 'lower': [1.0], 'q1': [2.0], 'median': [3.0], 'q3': [4.0], 'upper': [5.0]}),
        label='label', lower='lower', q1='q1', median='median', q3='q3', upper='upper',
        outliers=pl.DataFrame({'label': ['g1'], 'value': [6.5]}),
    )
    rose = PieEngine(data=pl.DataFrame({'lab': ['A', 'B'], 'v': [1.0, 4.0]}), label='lab', value='v', rose='radius')
    box_path = tmp_path / 'box.pptx'
    rose_path = tmp_path / 'rose.pptx'
    pe.Export(boxes, box_path, format='pptx', PptxFrameParams=frame)
    pe.Export(rose, rose_path, format='pptx', PptxFrameParams=frame)
    _assert_box_geometry(box_path, frame, lower=1.0, q1=2.0, median=3.0, q3=4.0, upper=5.0, outlier=6.5)
    _assert_rose_wedges(rose_path, {'A': 1.0, 'B': 4.0})
    record = {}
    for version, binary in binaries.items():
        record[version] = {}
        for label, source in (('box', box_path), ('rose', rose_path)):
            out = tmp_path / version / label
            out.mkdir(parents=True)
            profile = out / 'profile'
            profile.mkdir()
            completed = subprocess.run([
                str(binary), '--headless', '--norestore', '--nolockcheck',
                '-env:UserInstallation=file://' + str(profile),
                '--convert-to', 'pptx', '--outdir', str(out), str(source),
            ], check=False, capture_output=True, text=True, timeout=180)
            assert completed.returncode == 0, completed.stderr
            saved = out / source.name
            slide = zipfile.ZipFile(saved).read('ppt/slides/slide1.xml').decode()
            from slides_conformance import _slide_shapes
            saved_shapes = _slide_shapes(saved)
            source_shapes = _slide_shapes(source)
            record[version][label] = {
                'names': ':box:' in slide if label == 'box' else ':rose:' in slide,
                'q1': 'q1=2.0' in slide,
                'median': 'median=3.0' in slide,
                'upper': 'upper=5.0' in slide,
                'outlier': 'outlier=6.5' in slide,
                'value_1': 'value=1.0' in slide,
                'value_4': 'value=4.0' in slide,
                'rose_angle_72': False,
            }
            roles = ('iqr', 'median', 'whisker-hi', 'whisker-lo', 'cap-hi', 'cap-lo', 'outlier')
            for name, item in source_shapes.items():
                if label == 'box' and any(name.endswith(':' + role) for role in roles):
                    assert name in saved_shapes
                    # LibreOffice shifts these marks by a few hundred EMU, below the gap between statistics.
                    assert abs(saved_shapes[name]['y'] - item['y']) <= 2000
                    assert abs((saved_shapes[name]['cy'] or 0) - (item['cy'] or 0)) <= 2000
                if label == 'rose' and name.endswith(':rose:A'):
                    assert name in saved_shapes
                    assert saved_shapes[name]['guides'] == item['guides']
                    span = (item['guides']['adj2'] - item['guides']['adj1']) / 60000.0
                    record[version][label]['rose_angle_72'] = abs(span - 72.0) < 1e-6
            if version.startswith('25'):
                if label == 'box':
                    assert record[version][label]['q1'] and record[version][label]['median'] and record[version][label]['outlier']
                else:
                    assert record[version][label]['value_1'] and record[version][label]['value_4']
            else:
                # 24.2.7.2 drops shape alt text on ordinary save. The names, box geometry, and rose angles remain.
                assert not record[version][label]['q1']
                assert not record[version][label]['value_1']
    assert all(item['names'] for version in record.values() for item in version.values())
    assert all(item['rose_angle_72'] for item in (record['24.2.7.2']['rose'], record['25.2.7.2']['rose']))
    (tmp_path / 'lo-box-rose.json').write_text(json.dumps(record, indent=2) + '\n', encoding='utf-8')
    Path('/tmp/plotengine-box-rose-lo.json').write_text(json.dumps(record, indent=2) + '\n', encoding='utf-8')


@pytest.mark.parametrize("kind", ["bar", "line"])
def test_inline_categories_keep_labels_and_values(tmp_path, kind):
    path = tmp_path / "monthly sales.pptx"
    chart = pe.NativeChart(
        XAxisParams=pe.XAxisParams(type="category", data=["Jan", "Feb"]),
        YAxisParams=pe.YAxisParams(type="value"),
        SeriesParams=pe.SeriesParams(type=kind, name="Orders", data=[1.3, 2]))
    _export(chart, path)
    obj = next(s.chart for s in Presentation(str(path)).slides[0].shapes if s.has_chart)
    assert obj.series[0].name == "Orders"
    assert obj.series[0].values == (1.3, 2)
    assert [x.label for x in obj.plots[0].categories] == ["Jan", "Feb"]
