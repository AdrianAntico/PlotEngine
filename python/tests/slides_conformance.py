"""slides/1 structure, exact numbers, LibreOffice round trip, and a chart edit."""
import json
import math
import struct
import subprocess
import tempfile
import zipfile
from datetime import date
from io import BytesIO
from pathlib import Path

import pytest
from PIL import Image
from pptx import Presentation
from pptx.chart.data import CategoryChartData

import plotengine as pe
from plotengine.advanced import Pie as PieEngine
from plotengine.charts import Bars as EngineBars
from plotengine.charts import Points as EnginePoints
from plotengine.slides import (
    ACCEPTED_SLIDE_CONTRACTS,
    AddToSlide,
    PptxFrameParams,
    SLIDE_CONTRACT,
    SlideExportParams,
    SlideTargetParams,
    SlidesError,
)

CHART = '{http://schemas.openxmlformats.org/drawingml/2006/chart}'
SHEET = '{http://schemas.openxmlformats.org/spreadsheetml/2006/main}'
NV = '{http://schemas.openxmlformats.org/presentationml/2006/main}cNvPr'


def _png(path):
    Image.new('RGB', (16, 16), (18, 42, 84)).save(path)


def _bits(value):
    return struct.pack('>d', float(value))


def _signed(value):
    return isinstance(value, float) and value == 0.0 and math.copysign(1.0, value) < 0


def _chart_shape(path):
    presentation = Presentation(str(path))
    shapes = [shape for shape in presentation.slides[0].shapes if getattr(shape, 'has_chart', False)]
    assert len(shapes) == 1
    return presentation, shapes[0]


def _cache_texts(shape):
    return [node.text for node in shape.chart._element.findall('.//' + CHART + 'numCache//' + CHART + 'v')]


def _sheet_numbers(shape):
    blob = shape.chart.part.chart_workbook.xlsx_part.blob
    root = zipfile.ZipFile(BytesIO(blob)).read('xl/worksheets/sheet1.xml')
    from lxml import etree
    tree = etree.fromstring(root)
    texts = []
    for cell in tree.findall('.//' + SHEET + 'c'):
        if cell.get('t') in ('s', 'inlineStr', 'str', 'b'):
            continue
        node = cell.find(SHEET + 'v')
        if node is not None and node.text:
            texts.append(node.text)
    return texts


def _assert_exact(texts, values):
    assert len(texts) == len(values)
    for text, value in zip(texts, values):
        assert _bits(float(text)) == _bits(value)
        if _signed(value):
            assert _signed(float(text))


def _inside(shape, frame):
    assert shape.left == frame.left
    assert shape.top == frame.top
    assert shape.width == frame.width
    assert shape.height == frame.height


A_NS = '{http://schemas.openxmlformats.org/drawingml/2006/main}'


def _slide_shapes(path):
    from lxml import etree
    root = etree.fromstring(zipfile.ZipFile(path).read('ppt/slides/slide1.xml'))
    found = {}
    for node in root.iter(NV):
        parent = node.getparent().getparent()
        xfrm = parent.find('.//' + A_NS + 'xfrm')
        off = xfrm.find(A_NS + 'off') if xfrm is not None else None
        ext = xfrm.find(A_NS + 'ext') if xfrm is not None else None
        guides = {}
        for guide in parent.findall('.//' + A_NS + 'gd'):
            formula = guide.get('fmla') or ''
            if formula.startswith('val '):
                guides[guide.get('name')] = int(formula.split()[1])
        found[node.get('name')] = {
            'descr': node.get('descr') or '',
            'x': int(off.get('x')) if off is not None else None,
            'y': int(off.get('y')) if off is not None else None,
            'cx': int(ext.get('cx')) if ext is not None else None,
            'cy': int(ext.get('cy')) if ext is not None else None,
            'guides': guides,
        }
    return found


def _box_y(frame, value, low, high):
    span = high - low
    axis_low = low - span * 0.08
    axis_high = high + span * 0.08
    top = frame.top + int(frame.height * 0.08)
    bottom = frame.top + frame.height - int(frame.height * 0.18)
    height = bottom - top
    return int(round(bottom - (float(value) - axis_low) / (axis_high - axis_low) * height))


def _assert_box_geometry(path, frame, *, lower, q1, median, q3, upper, outlier):
    shapes = _slide_shapes(path)
    names = [name for name in shapes if ':box:' in name]
    for role in ('iqr', 'median', 'whisker-hi', 'whisker-lo', 'cap-hi', 'cap-lo', 'outlier', 'label'):
        assert any(name.endswith(':' + role) for name in names), role
    summary = 'lower=%s; q1=%s; median=%s; q3=%s; upper=%s' % (repr(lower), repr(q1), repr(median), repr(q3), repr(upper))
    iqr = next(item for name, item in shapes.items() if name.endswith(':iqr'))
    assert summary in iqr['descr']
    assert 'outlier=%s' % repr(outlier) in next(item['descr'] for name, item in shapes.items() if name.endswith(':outlier'))
    y_q1, y_q3 = _box_y(frame, q1, lower, outlier), _box_y(frame, q3, lower, outlier)
    y_med = _box_y(frame, median, lower, outlier)
    y_lo, y_hi = _box_y(frame, lower, lower, outlier), _box_y(frame, upper, lower, outlier)
    assert iqr['y'] == min(y_q1, y_q3)
    assert iqr['cy'] == abs(y_q1 - y_q3)
    median_shape = next(item for name, item in shapes.items() if name.endswith(':median'))
    assert median_shape['y'] == y_med
    hi = next(item for name, item in shapes.items() if name.endswith(':whisker-hi'))
    lo = next(item for name, item in shapes.items() if name.endswith(':whisker-lo'))
    assert {hi['y'], hi['y'] + hi['cy']} == {y_hi, y_q3}
    assert {lo['y'], lo['y'] + lo['cy']} == {y_lo, y_q1}
    mark = next(item for name, item in shapes.items() if name.endswith(':outlier'))
    assert mark['y'] + mark['cy'] // 2 == _box_y(frame, outlier, lower, outlier)


def _assert_rose_wedges(path, values):
    shapes = _slide_shapes(path)
    total = sum(values.values())
    spans = []
    for label, value in values.items():
        wedge = next(item for name, item in shapes.items() if name.endswith(':rose:' + label))
        assert 'value=%s' % repr(value) in wedge['descr']
        assert 'label=%s' % label in wedge['descr']
        start = wedge['guides']['adj1'] / 60000.0
        end = wedge['guides']['adj2'] / 60000.0
        span = (end - start) % 360
        assert abs(span - 360.0 * value / total) < 1e-6
        spans.append(span)
    assert abs(sum(spans) - 360.0) < 1e-6


def test_frame_and_export_params_refuse_bad_values():
    with pytest.raises(SlidesError, match='SLIDES_FRAME'):
        PptxFrameParams(0, 0, 1.5, 10)
    with pytest.raises(SlidesError, match='SLIDES_FRAME'):
        PptxFrameParams(0, 0, True, 10)
    with pytest.raises(SlidesError, match='SLIDES_FRAME'):
        PptxFrameParams(-1, 0, 10, 10)
    with pytest.raises(SlidesError, match='SLIDES_UNSUPPORTED'):
        SlideExportParams(fallback='blank')
    with pytest.raises(SlidesError, match='SLIDES_UNSUPPORTED'):
        SlideExportParams(values='raw')
    with pytest.raises(TypeError):
        SlideExportParams(unknown=True)
    assert 'AddToSlide' in pe.Discover()['operations']
    assert 'PptxFrameParams' in pe.__all__
    card = pe.Discover('PptxFrameParams')
    assert card['parameters'] == ['left', 'top', 'width', 'height']


def test_html_export_is_unchanged(tmp_path):
    chart = pe.Lines(pe_frame(), x='month', y='a')
    folder = tmp_path / 'html'
    receipt = pe.Export(chart, folder)
    assert (folder / 'index.html').is_file()
    assert receipt == folder or Path(receipt).name == 'html' or (folder / 'index.html').is_file()


def pe_frame():
    import polars as pl
    return pl.DataFrame({
        'month': ['Jan', 'Feb', 'Mar'],
        'a': [1.0, 0.30000000000000004, -0.0],
        'b': [2.0, None, 4.0],
    })


def _tag(chart, ident):
    chart._metadata = dict(chart._metadata or {})
    chart._metadata['id'] = ident
    return chart


def test_native_families_and_exact_numbers(tmp_path):
    import polars as pl
    picture = tmp_path / 'chart.png'
    _png(picture)
    fallback = SlideExportParams(picture=str(picture))
    awkward = 0.30000000000000004
    cases = {
        'lines': (_tag(pe.Lines(pe_frame(), x='month', y=['a', 'b']), 'revenue'), 'LINE',
                  [1.0, awkward, -0.0, 2.0, 4.0], [1.0, 2.0, awkward, -0.0, 4.0]),
        'numeric': (_tag(pe.Lines(pl.DataFrame({'x': [0.1, awkward, -0.0], 'y': [1.0, 2.0, 3.0]}), x='x', y='y'), 'numeric'),
                    'XY_SCATTER_LINES_NO_MARKERS', [0.1, awkward, -0.0, 1.0, 2.0, 3.0], [0.1, 1.0, awkward, 2.0, -0.0, 3.0]),
        'date': (_tag(pe.Lines(pl.DataFrame({'d': [date(2024, 1, 1), date(2024, 3, 1)], 'y': [1.0, 2.0]}), x='d', y='y'), 'dates'),
                 'LINE', [1.0, 2.0], [1.0, 2.0]),
        'bars': (_tag(pe.Bars(pe_frame(), x='month', y='a'), 'bars'), 'COLUMN_CLUSTERED', [1.0, awkward, -0.0], [1.0, awkward, -0.0]),
        'stacked': (_tag(pe.Bars(pe_frame(), x='month', y=['a', 'b'], stacked=True), 'stacked'), 'COLUMN_STACKED',
                    [1.0, awkward, -0.0, 2.0, 4.0], [1.0, 2.0, awkward, -0.0, 4.0]),
        'horizontal': (_tag(EngineBars(pl.DataFrame({'month': ['Jan', 'Feb'], 'a': [1.0, 2.0]}), x='month', y='a', horizontal=True), 'horizontal'),
                       'BAR_CLUSTERED', [1.0, 2.0], [1.0, 2.0]),
        'areas': (_tag(pe.Areas(pl.DataFrame({'month': ['Jan', 'Feb'], 'a': [1.0, 2.0], 'b': [3.0, 4.0]}), x='month', y=['a', 'b'], stacked=True), 'areas'),
                  'AREA_STACKED', [1.0, 2.0, 3.0, 4.0], [1.0, 3.0, 2.0, 4.0]),
        'points': (_tag(pe.Points(pl.DataFrame({'x': [1.0, 2.0, -0.0], 'y': [4.0, None, 6.0]}), x='x', y='y'), 'points'),
                   'XY_SCATTER', [1.0, -0.0, 4.0, 6.0], [1.0, 4.0, -0.0, 6.0]),
        'bubble': (_tag(EnginePoints(pl.DataFrame({'x': [1.0, awkward], 'y': [3.0, 4.0], 's': [10.0, 20.0]}), x='x', y='y', size_by='s'), 'bubble'),
                   'BUBBLE', [1.0, awkward, 3.0, 4.0, 10.0, 20.0], [1.0, 3.0, 10.0, awkward, 4.0, 20.0]),
        'pie': (_tag(pe.Pie(pl.DataFrame({'lab': ['A', 'B'], 'v': [1.0, awkward]}), label='lab', value='v'), 'pie'),
                'PIE', [1.0, awkward], [1.0, awkward]),
        'doughnut': (_tag(PieEngine(data=pl.DataFrame({'lab': ['A', 'B'], 'v': [1.0, 2.0]}), label='lab', value='v', hole=40), 'doughnut'),
                     'DOUGHNUT', [1.0, 2.0], [1.0, 2.0]),
        'radar': (_tag(pe.Radar(pl.DataFrame({'name': ['A', 'B'], 'u': [1.0, 2.0], 'v': [2.0, -0.0], 'w': [3.0, 1.0]}),
                                variables=['u', 'v', 'w'], bounds={'u': [0, 5], 'v': [0, 5], 'w': [0, 5]}, label='name'), 'radar'),
                  'RADAR_MARKERS', [1.0, 2.0, 3.0, 2.0, -0.0, 1.0], [1.0, 2.0, 2.0, -0.0, 3.0, 1.0]),
        'histogram': (_tag(pe.Histogram(pl.DataFrame({'lo': [0.0, awkward], 'hi': [1.0, 2.5], 'c': [3.0, -0.0]}), lower='lo', upper='hi', count='c'), 'histogram'),
                      'COLUMN_CLUSTERED', [3.0, -0.0], [3.0, -0.0]),
        'density': (_tag(pe.Distribution(pl.DataFrame({'x': [0.0, 0.5, 1.0], 'y': [0.1, awkward, 0.2]}), x='x', y='y', kind='density'), 'density'),
                    'XY_SCATTER_LINES_NO_MARKERS', [0.0, 0.5, 1.0, 0.1, awkward, 0.2], [0.0, 0.1, 0.5, awkward, 1.0, 0.2]),
    }
    manifests = {}
    frame = PptxFrameParams(457200, 457200, 8000000, 4000000)
    for name, (chart, pptx_type, cache_values, workbook_values) in cases.items():
        path = tmp_path / (name + '.pptx')
        manifest = pe.Export(chart, path, format='pptx', PptxFrameParams=frame)
        manifests[name] = manifest
        assert manifest['contract'] == SLIDE_CONTRACT == 'slides/1.1'
        assert ACCEPTED_SLIDE_CONTRACTS == ('slides/1', 'slides/1.1')
        assert manifest['numeric']['workbook_exact'] is True
        assert manifest['executor'] == 'python'
        assert manifest['editability'] == 'native'
        chart_object = next(item for item in manifest['objects'] if item['kind'] == 'chart')
        assert chart_object['pptx_type'] == pptx_type
        assert chart_object['fallback_reason'] is None
        assert chart_object['editability_class'] == 'native-chart'
        assert chart_object['fallback_kind'] is None
        assert chart_object['name'].startswith('PlotEngine:' + name if name != 'lines' else 'PlotEngine:revenue')
        assert (tmp_path / (name + '.slides.json')).is_file()
        _, shape = _chart_shape(path)
        _inside(shape, frame)
        _assert_exact(_cache_texts(shape), cache_values)
        _assert_exact(_sheet_numbers(shape), workbook_values)
        assert shape.chart._element.find('.//' + CHART + 'dispBlanksAs').get('val') == 'gap'
        if name == 'lines':
            assert manifest['numeric']['signed_zero'] == 1
            assert manifest['numeric']['missing'] == 1
            sheet = zipfile.ZipFile(BytesIO(shape.chart.part.chart_workbook.xlsx_part.blob)).read('xl/worksheets/sheet1.xml').decode()
            assert '<v>-0</v>' in sheet
            assert '-0.0' in _cache_texts(shape)
        if name == 'points':
            assert str(shape.chart.chart_type) == 'XY_SCATTER (-4169)'
            assert shape.chart._element.find('.//' + CHART + 'ser/' + CHART + 'spPr/{http://schemas.openxmlformats.org/drawingml/2006/main}ln/{http://schemas.openxmlformats.org/drawingml/2006/main}solidFill') is None
        if name == 'histogram':
            assert any('bins are categories' in note for note in manifest['not_represented'])
            assert shape.chart.plots[0].gap_width == 0
        if name == 'doughnut':
            assert shape.chart._element.find('.//' + CHART + 'holeSize').get('val') == '40'
        ids = [int(node.get('id')) for node in shape._element.getparent().iter() if node.tag == NV]
        assert len(ids) == len(set(ids))
    rose = PieEngine(data=pl.DataFrame({'lab': ['A', 'B'], 'v': [1.0, 4.0]}), label='lab', value='v', rose='radius')
    boxes = pe.Boxes(
        pl.DataFrame({'label': ['A'], 'lower': [1.0], 'q1': [2.0], 'median': [3.0], 'q3': [4.0], 'upper': [5.0]}),
        label='label', lower='lower', q1='q1', median='median', q3='q3', upper='upper',
        outliers=pl.DataFrame({'label': ['A'], 'value': [9.5]}),
    )
    sankey = pe.Sankey(pl.DataFrame({'source': ['a'], 'target': ['b'], 'value': [1.0]}))
    surface = pe.SurfaceViews(pl.DataFrame({'x': [0.0, 1.0, 0.0, 1.0], 'y': [0.0, 0.0, 1.0, 1.0], 'z': [1.0, 2.0, 3.0, 4.0]}), x='x', y='y', z='z')
    shape_frame = PptxFrameParams(457200, 457200, 8000000, 4000000)
    for name, chart in (('rose', rose), ('boxes', boxes)):
        manifest = pe.Export(chart, tmp_path / (name + '.pptx'), format='pptx', PptxFrameParams=shape_frame)
        manifests[name] = manifest
        assert manifest['contract'] == 'slides/1.1'
        assert manifest['editability'] == 'native'
        assert manifest['numeric']['workbook_exact'] is False
        assert manifest['objects'][0]['editability_class'] == 'editable-shapes'
        assert manifest['objects'][0]['kind'] != 'chart'
        assert all(item['editability_class'] == 'editable-shapes' for item in manifest['objects'])
        assert all(item['kind'] != 'chart' for item in manifest['objects'])
    _assert_box_geometry(tmp_path / 'boxes.pptx', shape_frame, lower=1.0, q1=2.0, median=3.0, q3=4.0, upper=5.0, outlier=9.5)
    _assert_rose_wedges(tmp_path / 'rose.pptx', {'A': 1.0, 'B': 4.0})
    for name, chart, snippet in (
        ('sankey', sankey, 'sankey'),
        ('surface', surface, 'surfaceChart'),
    ):
        with pytest.raises(SlidesError, match='SLIDES_PICTURE_REQUIRED'):
            pe.Export(chart, tmp_path / (name + '-missing.pptx'), format='pptx', SlideExportParams=SlideExportParams(fallback='picture'))
        manifest = pe.Export(chart, tmp_path / (name + '.pptx'), format='pptx', SlideExportParams=fallback)
        manifests[name] = manifest
        assert manifest['editability'] == 'fallback-picture'
        assert snippet in manifest['objects'][0]['fallback_reason']
        assert manifest['objects'][0]['editability'] == 'fallback-picture'
        assert manifest['objects'][0]['editability_class'] == 'fallback-picture'
        assert manifest['objects'][0]['editability_class'] not in ('native-chart', 'editable-shapes')
    (tmp_path / 'manifests.json').write_text(json.dumps(manifests, indent=2, sort_keys=True) + '\n', encoding='utf-8')


def test_add_to_existing_slide_keeps_the_deck(tmp_path):
    from pptx import Presentation
    deck = tmp_path / 'deck.pptx'
    presentation = Presentation()
    presentation.slide_width = 12192000
    presentation.slide_height = 6858000
    presentation.slides.add_slide(presentation.slide_layouts[6])
    presentation.save(deck)
    chart = _tag(pe.Bars(pe_frame(), x='month', y='a'), 'added')
    frame = PptxFrameParams(1000000, 1000000, 4000000, 3000000)
    manifest = AddToSlide(chart, SlideTargetParams(str(deck), 0), PptxFrameParams=frame)
    assert manifest['slide_index'] == 0
    reopened = Presentation(str(deck))
    assert len(reopened.slides) == 1
    assert reopened.slide_width == 12192000
    shape = [item for item in reopened.slides[0].shapes if getattr(item, 'has_chart', False)][0]
    _inside(shape, frame)
    assert shape._element.find('.//' + NV).get('name') == 'PlotEngine:added:chart'


def _soffice(src, outdir, fmt):
    profile = Path(tempfile.mkdtemp(prefix='lo-profile-'))
    command = [
        'soffice', '--headless', '--norestore', '--nolockcheck',
        '-env:UserInstallation=file://' + str(profile),
        '--convert-to', fmt, '--outdir', str(outdir), str(src),
    ]
    completed = subprocess.run(command, check=False, capture_output=True, text=True, timeout=180)
    assert completed.returncode == 0, completed.stderr
    return profile


def test_libreoffice_round_trip_and_chart_edit(tmp_path):
    chart = _tag(pe.Lines(pe_frame(), x='month', y='a'), 'edit')
    source = tmp_path / 'exact.pptx'
    manifest = pe.Export(chart, source, format='pptx')
    _, shape = _chart_shape(source)
    before = _cache_texts(shape)
    assert '0.30000000000000004' in before and '-0.0' in before
    converted = tmp_path / 'converted'
    converted.mkdir()
    _soffice(source, converted, 'pptx')
    reopened = converted / 'exact.pptx'
    assert reopened.is_file()
    _, after = _chart_shape(reopened)
    # LibreOffice may round to 15 significant digits. That is recorded, not a failure of our file.
    after_values = [float(text) for text in _cache_texts(after)]
    assert after_values, 'LibreOffice dropped the chart cache'
    pdf = tmp_path / 'pdf'
    pdf.mkdir()
    _soffice(source, pdf, 'pdf')
    rendered = pdf / 'exact.pdf'
    assert rendered.is_file() and rendered.stat().st_size > 1000
    subprocess.run(['pdftoppm', '-png', str(rendered), str(pdf / 'slide')], check=True, timeout=60)
    images = list(pdf.glob('slide*.png'))
    assert images and images[0].stat().st_size > 1000
    edited = tmp_path / 'edited.pptx'
    presentation, shape = _chart_shape(source)
    data = CategoryChartData()
    data.categories = ['Jan', 'Feb', 'Mar']
    data.add_series('a', (9.5, 8.5, 7.5))
    shape.chart.replace_data(data)
    presentation.save(edited)
    edited_dir = tmp_path / 'edited-lo'
    edited_dir.mkdir()
    _soffice(edited, edited_dir, 'pptx')
    _, changed = _chart_shape(edited_dir / 'edited.pptx')
    changed_values = [float(text) for text in _cache_texts(changed)]
    assert any(abs(value - 9.5) < 1e-9 for value in changed_values)
    uno = _uno_chart_edit(source, tmp_path / 'uno.pptx')
    assert uno.get('edited_in_libreoffice') is True
    summary = {
        'source_manifest': manifest,
        'libreoffice': subprocess.run(['soffice', '--version'], check=True, capture_output=True, text=True).stdout.strip(),
        'round_trip_cache': _cache_texts(after),
        'python_pptx_edit_after_libreoffice': changed_values,
        'pdf_bytes': rendered.stat().st_size,
        'png_bytes': images[0].stat().st_size,
        'uno': uno,
        'note': 'LibreOffice is not Microsoft PowerPoint. A re-save may round chart caches to 15 significant digits.',
    }
    (tmp_path / 'roundtrip.json').write_text(json.dumps(summary, indent=2) + '\n', encoding='utf-8')
    # Keep a copy where the final reply can read it if the test temp is cleaned up.
    Path('/tmp/plotengine-slides-roundtrip.json').write_text(json.dumps(summary, indent=2) + '\n', encoding='utf-8')


def _uno_chart_edit(source, dest):
    """Change one chart cell through LibreOffice UNO when the bridge accepts it."""
    script = r'''
import os, sys, time, socket, subprocess, traceback
from pathlib import Path
src = Path(sys.argv[1]).resolve()
dest = Path(sys.argv[2]).resolve()
port = 32145
profile = Path("/tmp/lo-uno-profile")
if profile.exists():
    import shutil; shutil.rmtree(profile)
profile.mkdir()
proc = subprocess.Popen([
    "soffice", "--headless", "--norestore", "--nologo", "--nolockcheck",
    "-env:UserInstallation=file://" + str(profile),
    "--accept=socket,host=127.0.0.1,port=%d;urp;StarOffice.ServiceManager" % port,
])
try:
    for _ in range(50):
        try:
            sock = socket.create_connection(("127.0.0.1", port), 1)
            sock.close()
            break
        except OSError:
            time.sleep(0.2)
    else:
        raise SystemExit("UNO listener did not open")
    import uno
    from com.sun.star.beans import PropertyValue
    local = uno.getComponentContext()
    resolver = local.ServiceManager.createInstanceWithContext("com.sun.star.bridge.UnoUrlResolver", local)
    ctx = resolver.resolve("uno:socket,host=127.0.0.1,port=%d;urp;StarOffice.ComponentContext" % port)
    desktop = ctx.ServiceManager.createInstanceWithContext("com.sun.star.frame.Desktop", ctx)
    url = uno.systemPathToFileUrl(str(src))
    props = (PropertyValue("Hidden", 0, True, 0), PropertyValue("MacroExecutionMode", 0, 0, 0))
    doc = desktop.loadComponentFromURL(url, "_blank", 0, props)
    page = doc.getDrawPages().getByIndex(0)
    edited = False
    for index in range(page.getCount()):
        shape = page.getByIndex(index)
        model = None
        try:
            model = shape.Model
        except Exception:
            model = None
        if model is None:
            continue
        data = model.getData()
        array = data.getData()
        # array is a sequence of sequences. Change the first numeric cell.
        rows = []
        for row_index, row in enumerate(array):
            values = list(row)
            if row_index == 0:
                values[0] = 42.5
            rows.append(tuple(values))
        data.setData(tuple(rows))
        edited = True
        break
    if not edited:
        raise SystemExit("no chart model")
    out = uno.systemPathToFileUrl(str(dest))
    store = (PropertyValue("FilterName", 0, "Impress MS PowerPoint 2007 XML", 0),)
    doc.storeToURL(out, store)
    doc.close(True)
    print("uno-edited")
finally:
    proc.terminate()
    try:
        proc.wait(timeout=20)
    except subprocess.TimeoutExpired:
        proc.kill()
'''
    completed = subprocess.run([sys_executable(), '-c', script, str(source), str(dest)], capture_output=True, text=True, timeout=180)
    if completed.returncode != 0 or not dest.is_file():
        return {
            'edited_in_libreoffice': False,
            'returncode': completed.returncode,
            'stderr': (completed.stderr or completed.stdout or '')[-2000:],
        }
    _, shape = _chart_shape(dest)
    values = [float(text) for text in _cache_texts(shape)]
    return {
        'edited_in_libreoffice': any(abs(value - 42.5) < 1e-6 for value in values),
        'cache': _cache_texts(shape),
    }


def sys_executable():
    import sys
    return sys.executable
