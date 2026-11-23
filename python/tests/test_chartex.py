"""Office chartex parts for the families Office can lay out from the data.

The bar is the package: a chartex part, the supplied values including ``-0.0``,
and the MS-ODRAWXML series layouts obtained from the published specification.
PowerPoint acceptance is not claimed.
"""
import zipfile
from io import BytesIO
from xml.etree import ElementTree

import polars as pl

import plotengine as pe

CX = '{http://schemas.microsoft.com/office/drawing/2014/chartex}'
# ST_SeriesLayout from MS-ODRAWXML, obtained 2026-11-23.
LAYOUTS = {'boxWhisker', 'clusteredColumn', 'funnel', 'paretoLine', 'regionMap', 'sunburst', 'treemap', 'waterfall'}


def _export(chart, path):
    return pe.Export(chart, path, format='pptx', overwrite=True)


def _part(path, suffix):
    with zipfile.ZipFile(path) as package:
        name = next(item for item in package.namelist() if item.startswith('ppt/charts/chartEx') and item.endswith('.xml'))
        xml = package.read(name)
        book_name = next(item for item in package.namelist() if item.endswith('.xlsx') and 'chartex' in item)
        book = package.read(book_name)
        types = package.read('[Content_Types].xml')
    return name, xml, book, types


def _assert_fallback(path):
    """The slide carries a picture branch that points at a real image part."""
    mc = '{http://schemas.openxmlformats.org/markup-compatibility/2006}'
    drawing = '{http://schemas.openxmlformats.org/drawingml/2006/main}'
    embed = '{http://schemas.openxmlformats.org/officeDocument/2006/relationships}embed'
    with zipfile.ZipFile(path) as package:
        slide_name = next(item for item in package.namelist() if item.startswith('ppt/slides/slide') and item.endswith('.xml'))
        raw = package.read(slide_name)
        rel_name = 'ppt/slides/_rels/' + slide_name.rsplit('/', 1)[1] + '.rels'
        rels = ElementTree.fromstring(package.read(rel_name))
    assert b'http://schemas.microsoft.com/office/drawing/2015/9/8/chartex' in raw
    root = ElementTree.fromstring(raw)
    alternate = root.find('.//' + mc + 'AlternateContent')
    assert alternate is not None
    assert 'cx1' in (alternate.get(mc + 'Ignorable') or '').split()
    choice = alternate.find(mc + 'Choice')
    assert choice is not None and choice.get('Requires') == 'cx1'
    assert choice.find('.//' + CX + 'chart') is not None
    blip = alternate.find(mc + 'Fallback').find('.//' + drawing + 'blip')
    image_id = blip.get(embed)
    target = next(rel.get('Target') for rel in rels if rel.get('Id') == image_id)
    media = 'ppt/slides/' + target
    while '/../' in '/' + media:
        media = media.replace('/slides/../', '/')
    with zipfile.ZipFile(path) as package:
        image = package.read(media)
    assert image.startswith(b'<?xml') or b'<svg' in image[:200]
    assert b'-0.0' in image
    assert b'vector table' not in image
    assert b'<polygon' in image or image.count(b'<rect') > 1
    assert len(image) > 200


def _assert_chartex(path, layout, tokens):
    name, xml, book, types = _part(path, layout)
    root = ElementTree.fromstring(xml)
    assert root.tag == CX + 'chartSpace'
    series = root.find('.//' + CX + 'series')
    assert series.get('layoutId') in LAYOUTS
    assert series.get('layoutId') == layout
    assert series.get('uniqueId')
    assert series.find(CX + 'dataId') is not None
    text = xml.decode()
    for token in tokens:
        assert token in text
    assert b'application/vnd.ms-office.chartex+xml' in types
    assert name.encode() in types or name[1:].encode() in types or b'chartEx' in types
    with zipfile.ZipFile(BytesIO(book)) as sheet:
        cells = sheet.read('xl/worksheets/sheet1.xml')
    assert b'<v>-0</v>' in cells
    _assert_fallback(path)


def test_treemap_and_sunburst_are_chartex_and_keep_signed_zero(tmp_path):
    frame = pl.DataFrame({
        'id': ['root', 'left', 'right'],
        'parent': [None, 'root', 'root'],
        'value': [10.0, -0.0, 0.30000000000000004],
        'label': ['All', 'Left', 'Right'],
    })
    for name, chart, layout in (
        ('tree', pe.Treemap(data=frame, roots=['root'], label='label'), 'treemap'),
        ('sun', pe.Sunburst(data=frame, roots=['root'], label='label'), 'sunburst'),
    ):
        manifest = _export(chart, tmp_path / (name + '.pptx'))
        assert manifest['objects'][0]['editability_class'] == 'native-chart'
        assert manifest['objects'][0]['pptx_type'] == 'chartEx'
        assert manifest['numeric']['signed_zero'] >= 1
        assert manifest['numeric']['workbook_exact'] is True
        _assert_chartex(tmp_path / (name + '.pptx'), layout, ['-0.0', '0.30000000000000004', 'Left', 'Right'])
        assert SlideCapabilities_native(name if name == 'tree' else 'Sunburst')


def SlideCapabilities_native(family):
    row = pe.SlideCapabilities(family='Treemap' if family == 'tree' else family)[0]
    assert row['editability_class'] == 'native-chart'
    assert row['fallback_kind'] is None
    return True


def test_funnel_is_a_chartex_of_the_supplied_stages(tmp_path):
    chart = pe.Funnel(pl.DataFrame({'lab': ['open', 'won'], 'v': [-0.0, 4.0]}), label='lab', value='v')
    manifest = _export(chart, tmp_path / 'funnel.pptx')
    assert manifest['objects'][0]['pptx_type'] == 'chartEx'
    assert manifest['numeric']['signed_zero'] >= 1
    _assert_chartex(tmp_path / 'funnel.pptx', 'funnel', ['-0.0', 'open', 'won'])


def test_boxes_stay_shapes_because_office_recomputes_quartiles():
    row = pe.SlideCapabilities(family='Boxes')[0]
    assert row['editability_class'] == 'editable-shapes'
    assert 'five-number summary' in row['reason']


def test_picture_families_name_the_office_gap():
    pictures = [row for row in pe.SlideCapabilities() if row['editability_class'] == 'fallback-picture']
    assert len(pictures) == 22
    reasons = {row['family']: row['reason'] for row in pictures}
    assert 'surfaceChart' in reasons['Surface3D']
    assert 'regionMap' in reasons['Choropleth']
    assert 'SmartArt' in reasons['Tree']
    assert all(row['family'] not in ('Treemap', 'Sunburst', 'Funnel') for row in pictures)
