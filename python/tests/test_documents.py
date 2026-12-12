"""Word chart parts, exact embedded numbers, vector fallback, and vector PDF.

LibreOffice 24.2 is evidence that the package opens. It is not Microsoft
Office and it is not Windows.
"""
import math
import struct
import subprocess
import tempfile
import zipfile
from io import BytesIO
from pathlib import Path

import pytest
from lxml import etree

import plotengine as pe
from plotengine.documents import (
    AddToDocument,
    DocumentCapabilities,
    DocumentError,
    DocumentExportParams,
    DocumentParams,
)
from plotengine.pdfwrite import PDFError, PDFParams, SavePDF
from plotengine.slides import AddToSlide, PptxFrameParams, SlideTargetParams

CHART = '{http://schemas.openxmlformats.org/drawingml/2006/chart}'
SHEET = '{http://schemas.openxmlformats.org/spreadsheetml/2006/main}'
REL = '{http://schemas.openxmlformats.org/package/2006/relationships}'
EMU_W = 5486400
EMU_H = 3657600


def office_binary():
    import os
    import shutil
    return shutil.which('soffice.com' if os.name == 'nt' else 'soffice') or 'soffice'


def _bars():
    chart = pe.Bars(
        __import__('polars').DataFrame({'month': ['Jan', 'Feb', 'Mar'], 'a': [1.0, 0.30000000000000004, -0.0]}),
        x='month',
        y='a',
    )
    chart._metadata = dict(chart._metadata or {})
    chart._metadata['id'] = 'shared'
    return chart


def _bits(value):
    return struct.pack('>d', float(value))


def _signed(value):
    return isinstance(value, float) and value == 0.0 and math.copysign(1.0, value) < 0


def _cache(xml):
    root = etree.fromstring(xml)
    return [node.text for node in root.findall('.//' + CHART + 'numCache//' + CHART + 'v')]


def _sheet(blob):
    root = etree.fromstring(zipfile.ZipFile(BytesIO(blob)).read('xl/worksheets/sheet1.xml'))
    texts = []
    for cell in root.findall('.//' + SHEET + 'c'):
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


def _resolve(base, target):
    if target.startswith('/'):
        path = target[1:]
    else:
        path = str(Path(base).parent.parent / target)
    parts = []
    for part in Path(path).as_posix().split('/'):
        if part == '..':
            if parts:
                parts.pop()
        elif part and part != '.':
            parts.append(part)
    return '/'.join(parts)


def _validate_ooxml(path):
    archive = zipfile.ZipFile(path)
    names = set(archive.namelist())
    assert '[Content_Types].xml' in names
    assert 'word/document.xml' in names
    assert 'word/_rels/document.xml.rels' in names
    types = etree.fromstring(archive.read('[Content_Types].xml'))
    for node in types:
        part = node.get('PartName')
        if part:
            assert part.startswith('/')
            assert part[1:] in names
    for name in names:
        if not name.endswith('.rels'):
            continue
        rels = etree.fromstring(archive.read(name))
        for rel in rels:
            if rel.get('TargetMode') == 'External':
                continue
            target = _resolve(name, rel.get('Target'))
            assert target in names, (name, rel.get('Target'), target)
    document = etree.fromstring(archive.read('word/document.xml'))
    rels = etree.fromstring(archive.read('word/_rels/document.xml.rels'))
    ids = {rel.get('Id'): rel.get('Target') for rel in rels}
    ns_r = '{http://schemas.openxmlformats.org/officeDocument/2006/relationships}'
    for node in document.iter():
        for attr in ('id', 'embed'):
            value = node.get(ns_r + attr)
            if value:
                assert value in ids
    return archive


def test_constructors_and_discovery():
    with pytest.raises(DocumentError, match='DOCUMENT_FRAME'):
        DocumentParams('a.docx', 0, 1.5, 10)
    with pytest.raises(DocumentError, match='DOCUMENT_TARGET'):
        DocumentParams('a.docx', -1, 10, 10)
    with pytest.raises(DocumentError, match='DOCUMENT_UNSUPPORTED'):
        DocumentExportParams(fallback='picture')
    with pytest.raises(PDFError, match='PDF_FRAME'):
        PDFParams('a.pdf', 612.0, 400)
    assert 'AddToDocument' in pe.Discover()['operations']
    assert 'SavePDF' in pe.Discover()['operations']
    card = pe.Discover('AddToDocument')
    assert 'DocumentParams' in card['parameters']
    assert 'DocumentParams' in card['required']
    assert 'PDFParams' in pe.Discover('SavePDF')['required']


def test_capabilities_name_native_charts_and_vector_fallbacks():
    rows = DocumentCapabilities()
    by = {(row['family'], row['kind']): row['placement'] for row in rows}
    for family in ('Lines', 'Areas', 'Bars', 'Points', 'Pie', 'Radar', 'Histogram', 'Candles'):
        assert by[(family, None)] == 'native-chart'
    for family in ('Heatmap', 'Boxes'):
        assert by[(family, None)] == 'native-table'
    for family in ('Sankey', 'Treemap', 'Choropleth', 'Funnel', 'Gauge'):
        assert by[(family, None)] == 'vector-image'
    assert by[('Distribution', 'ridge')] == 'vector-image'
    assert by[('Distribution', 'density')] == 'native-chart'
    with pytest.raises(DocumentError, match='SLIDES_UNSUPPORTED'):
        DocumentCapabilities(family='NotAFamily')


def test_native_chart_reuses_slide_numbers_and_validates(tmp_path):
    chart = _bars()
    path = tmp_path / 'bars.docx'
    manifest = AddToDocument(chart, DocumentParams=DocumentParams(str(path), 0, EMU_W, EMU_H))
    assert manifest['contract'] == 'documents/1'
    assert manifest['editability'] == 'native'
    assert manifest['objects'][0]['editability_class'] == 'native-chart'
    assert manifest['objects'][0]['office_chart'] == 'COLUMN_CLUSTERED'
    assert manifest['objects'][0]['fallback_reason'] is None
    assert manifest['numeric']['workbook_exact'] is True
    assert manifest['numeric']['signed_zero'] == 1
    assert manifest['acceptance']['evidence'] == 'LibreOffice'
    assert 'Microsoft Office' in manifest['acceptance']['note']
    assert 'Windows' in manifest['acceptance']['note']
    archive = _validate_ooxml(path)
    chart_xml = archive.read('word/charts/chart1.xml')
    assert b'chartSpace' in chart_xml
    assert b'barChart' in chart_xml or b'c:barChart' in chart_xml
    workbook_name = next(name for name in archive.namelist() if name.startswith('word/embeddings/'))
    cache = _cache(chart_xml)
    sheet = _sheet(archive.read(workbook_name))
    supplied = [1.0, 0.30000000000000004, -0.0]
    _assert_exact(cache, supplied)
    _assert_exact(sheet, supplied)
    assert '0.30000000000000004' in cache
    assert any(text in ('-0.0', '-0') for text in cache)
    assert any(text in ('-0.0', '-0') for text in sheet)
    deck = tmp_path / 'bars.pptx'
    from pptx import Presentation
    presentation = Presentation()
    presentation.slides.add_slide(presentation.slide_layouts[6])
    presentation.save(deck)
    slide = AddToSlide(
        chart,
        SlideTargetParams(str(deck), 0),
        PptxFrameParams=PptxFrameParams(0, 0, EMU_W, EMU_H),
    )
    assert slide['objects'][0]['pptx_type'] == manifest['objects'][0]['office_chart']
    pptx = zipfile.ZipFile(deck)
    slide_cache = _cache(pptx.read('ppt/charts/chart1.xml'))
    assert cache == slide_cache


def test_second_chart_and_vector_fallback_report_the_reason(tmp_path):
    path = tmp_path / 'report.docx'
    AddToDocument(_bars(), DocumentParams=DocumentParams(str(path), 0, EMU_W, EMU_H))
    heat = pe.Heatmap(
        __import__('polars').DataFrame({
            'x': ['Mon', 'Tue', 'Mon'],
            'y': ['A', 'A', 'B'],
            'v': [0.1, -0.0, 0.30000000000000004],
        }),
        x='x', y='y', value='v',
    )
    heat._metadata = dict(heat._metadata or {})
    heat._metadata['id'] = 'heat'
    sankey = pe.Sankey(__import__('polars').DataFrame({'source': ['a'], 'target': ['b'], 'value': [1.0]}))
    with pytest.raises(DocumentError, match='DOCUMENT_UNSUPPORTED'):
        AddToDocument(
            sankey,
            DocumentParams=DocumentParams(str(path), 1, EMU_W, EMU_H),
            DocumentExportParams=DocumentExportParams(fallback='refuse'),
        )
    manifest = AddToDocument(heat, DocumentParams=DocumentParams(str(path), 1, EMU_W, EMU_H))
    assert manifest['editability'] == 'native'
    assert manifest['objects'][0]['kind'] == 'native-table'
    assert manifest['objects'][0]['editability_class'] == 'native-table'
    assert manifest['objects'][0]['fallback_reason'] is None
    assert manifest['numeric']['workbook_exact'] is False
    assert manifest['numeric']['signed_zero'] >= 1
    archive = _validate_ooxml(path)
    assert 'word/charts/chart1.xml' in archive.namelist()
    assert not any(name.endswith('.svg') for name in archive.namelist())
    document = archive.read('word/document.xml').decode('utf-8')
    assert '<w:tbl' in document
    assert '-0.0' in document
    assert '0.30000000000000004' in document
    assert document.count('</w:drawing>') == 1


def test_pdf_is_vector_and_keeps_exact_text(tmp_path):
    path = tmp_path / 'bars.pdf'
    manifest = SavePDF(_bars(), PDFParams=PDFParams(str(path), 612, 396))
    assert manifest['contract'] == 'pdf/1'
    assert manifest['vector'] is True
    assert manifest['raster'] is False
    assert manifest['numeric']['signed_zero'] == 1
    assert manifest['acceptance']['claim'] == 'none'
    data = path.read_bytes()
    assert data.startswith(b'%PDF-1.4')
    assert b'/Subtype /Image' not in data
    assert b' re' in data
    assert b'-0.0' in data
    assert b'0.30000000000000004' in data
    lines = tmp_path / 'lines.pdf'
    SavePDF(
        pe.Lines(
            __import__('polars').DataFrame({'x': [0.0, 1.0, 2.0], 'y': [-0.0, 0.30000000000000004, 1.0]}),
            x='x', y='y',
        ),
        PDFParams=PDFParams(str(lines), 612, 396),
    )
    line_pdf = lines.read_bytes()
    assert b' l' in line_pdf and b'/Subtype /Image' not in line_pdf
    assert b'-0.0' in line_pdf and b'0.30000000000000004' in line_pdf
    heat = tmp_path / 'heat.pdf'
    heat_manifest = SavePDF(
        pe.Heatmap(
            __import__('polars').DataFrame({'x': ['A'], 'y': ['B'], 'v': [-0.0]}),
            x='x', y='y', value='v',
        ),
        PDFParams=PDFParams(str(heat), 480, 360),
    )
    assert heat_manifest['fallback_reason']
    assert heat.read_bytes().startswith(b'%PDF')
    assert b'/Subtype /Image' not in heat.read_bytes()


def _soffice(src, outdir, fmt):
    profile = Path(tempfile.mkdtemp(prefix='lo-profile-'))
    command = [
        office_binary(), '--headless', '--norestore', '--nolockcheck',
        '-env:UserInstallation=' + profile.resolve().as_uri(),
        '--convert-to', fmt, '--outdir', str(outdir), str(src),
    ]
    completed = subprocess.run(command, check=False, capture_output=True, text=True, timeout=180)
    assert completed.returncode == 0, completed.stderr + completed.stdout
    return completed


def test_libreoffice_opens_docx_and_pdf(tmp_path):
    """LibreOffice evidence only. This does not accept the file in Microsoft Office."""
    version = subprocess.run([office_binary(), '--version'], check=True, capture_output=True, text=True).stdout.strip()
    assert version.startswith('LibreOffice')
    docx = tmp_path / 'bars.docx'
    AddToDocument(_bars(), DocumentParams=DocumentParams(str(docx), 0, EMU_W, EMU_H))
    out = tmp_path / 'lo-pdf'
    out.mkdir()
    _soffice(docx, out, 'pdf')
    rendered = out / 'bars.pdf'
    assert rendered.is_file() and rendered.stat().st_size > 1000
    assert rendered.read_bytes().startswith(b'%PDF')
    again = tmp_path / 'lo-docx'
    again.mkdir()
    _soffice(docx, again, 'docx')
    opened = again / 'bars.docx'
    assert opened.is_file()
    package = zipfile.ZipFile(opened)
    chart = next(name for name in package.namelist() if name.startswith('word/charts/chart') and name.endswith('.xml'))
    assert _cache(package.read(chart)), 'LibreOffice dropped the chart cache'
    pdf = tmp_path / 'direct.pdf'
    SavePDF(_bars(), PDFParams=PDFParams(str(pdf), 612, 396))
    pdf_out = tmp_path / 'lo-from-pdf'
    pdf_out.mkdir()
    _soffice(pdf, pdf_out, 'pdf')
    opened_pdf = pdf_out / 'direct.pdf'
    assert opened_pdf.is_file() and opened_pdf.stat().st_size > 500
    note = {
        'libreoffice': version,
        'docx_pdf_bytes': rendered.stat().st_size,
        'pdf_bytes': opened_pdf.stat().st_size,
        'note': 'LibreOffice evidence only. This is not Microsoft Office or Windows acceptance.',
    }
    Path('/tmp/plotengine-documents-libreoffice.txt').write_text(
        version + '\n' + str(note) + '\n', encoding='utf-8',
    )
