"""Word documents for one PlotEngine chart.

A chart with a native Office type is a DrawingML chart part plus the embedded
workbook produced by the PowerPoint writer (``_write_chart`` and
``patch_chart``). That is the only chart-XML path. Boxes and heatmaps have no
Office chart type; Word writes them as a table of the supplied values, the
same numbers the slide draws as shapes or a table. Every other family without
a chart type stays a high-resolution SVG, and the manifest says so.

LibreOffice can open these files. This writer does not claim Microsoft Word
or Windows acceptance.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import platform
import sys
import tempfile
import zipfile
from dataclasses import dataclass
from pathlib import Path

from lxml import etree

from .pdfwrite import PDFError, PDFParams, SavePDF
from .slide_capabilities import CapabilityError
from .slide_capabilities import SlideCapabilities as _query_capabilities
from .slide_draw import cell_text
from .slides import (
    SlidesError,
    _component_id,
    _count_numbers,
    _describe,
    _document,
    _engine_commit,
    _plotted_points,
    _require_pptx,
    _signed,
    _xml_text,
)
from .vector_scene import svg_bytes, vector_scene

DOCUMENT_CONTRACT = 'documents/1'
_ACCEPTANCE = (
    'LibreOffice evidence only. This writer does not claim Microsoft Office or Windows acceptance.'
)
_W = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'
_R = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships'
_WP = 'http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing'
_A = 'http://schemas.openxmlformats.org/drawingml/2006/main'
_C = 'http://schemas.openxmlformats.org/drawingml/2006/chart'
_PIC = 'http://schemas.openxmlformats.org/drawingml/2006/picture'
_CT = 'http://schemas.openxmlformats.org/package/2006/content-types'
_REL = 'http://schemas.openxmlformats.org/package/2006/relationships'
_CHART_REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/chart'
_IMAGE_REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/image'
_PACKAGE_REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/package'
_CUSTOM_REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/customXml'
_CUSTOM_PROPS_REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/customXmlProps'
_STYLES_REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles'
_SETTINGS_REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings'


class DocumentError(Exception):
    """A documents/1 refusal. The message starts with the contract code."""

    def __init__(self, code: str, message: str):
        self.code = code
        super().__init__(code + ': ' + message)


def _int_value(value, name, *, positive, code):
    if isinstance(value, bool) or not isinstance(value, int):
        raise DocumentError(code, name + ' requires an integer')
    if positive and value <= 0:
        raise DocumentError(code, name + ' must be greater than 0')
    if not positive and value < 0:
        raise DocumentError(code, name + ' must be greater than or equal to 0')
    return value


def _flag(value, name):
    if type(value) is not bool:
        raise DocumentError('DOCUMENT_UNSUPPORTED', name + ' requires a boolean')
    return value


@dataclass(frozen=True)
class DocumentParams:
    """Where one chart sits in a .docx file.

    ``path`` is the document. A missing file is created when ``index`` is 0.
    ``index`` is the 0-based paragraph at which the chart is inserted.
    ``width`` and ``height`` are positive integers in English Metric Units
    (914400 per inch). Floats, booleans and None are refused.
    """

    path: str
    index: int
    width: int
    height: int

    def __post_init__(self):
        if not isinstance(self.path, str) or not self.path:
            raise DocumentError('DOCUMENT_TARGET', 'DocumentParams.path requires a file path')
        object.__setattr__(self, 'index', _int_value(self.index, 'DocumentParams.index', positive=False, code='DOCUMENT_TARGET'))
        object.__setattr__(self, 'width', _int_value(self.width, 'DocumentParams.width', positive=True, code='DOCUMENT_FRAME'))
        object.__setattr__(self, 'height', _int_value(self.height, 'DocumentParams.height', positive=True, code='DOCUMENT_FRAME'))


@dataclass(frozen=True, kw_only=True)
class DocumentExportParams:
    """How one chart is written into a document.

    ``fallback`` is ``vector`` or ``refuse``. A vector fallback is an SVG
    drawn by PlotEngine. ``title`` and ``caption`` draw the chart's own title
    and caption. ``values`` is ``display`` or ``exact``. Painted data labels
    are the supplied value text in both modes. ``sidecar`` embeds the chart
    document when true.
    """

    fallback: str = 'vector'
    title: bool = False
    caption: bool = False
    alt_text: str | None = None
    values: str = 'display'
    sidecar: bool = True

    def __post_init__(self):
        if self.fallback not in ('vector', 'refuse'):
            raise DocumentError('DOCUMENT_UNSUPPORTED', "DocumentExportParams.fallback is 'vector' or 'refuse'")
        for name in ('title', 'caption', 'sidecar'):
            _flag(getattr(self, name), 'DocumentExportParams.' + name)
        if self.values not in ('display', 'exact'):
            raise DocumentError('DOCUMENT_UNSUPPORTED', "DocumentExportParams.values is 'display' or 'exact'")
        if self.alt_text is not None:
            if not isinstance(self.alt_text, str):
                raise DocumentError('DOCUMENT_TEXT_XML', 'DocumentExportParams.alt_text requires text')
            _xml_text(self.alt_text, 'component', 'alt_text')


def harvest_office_chart(chart, plan, width, height):
    """Build the DrawingML chart part and embedded workbook.

    This calls the PowerPoint writer's ``_write_chart`` and ``patch_chart``.
    Callers place those bytes; they do not construct a second chart XML.
    """
    from pptx import Presentation
    from pptx.oxml.ns import qn

    from .slide_draw import patch_chart
    from .slides import PptxFrameParams, _write_chart

    _require_pptx()
    presentation = Presentation()
    presentation.slide_width = max(int(width), 914400)
    presentation.slide_height = max(int(height), 914400)
    slide = presentation.slides.add_slide(presentation.slide_layouts[6])
    frame = PptxFrameParams(0, 0, int(width), int(height))
    graphic = _write_chart(slide, chart, plan, frame)
    patch_chart(graphic.chart, plan)
    element = graphic.chart._element
    external = element.find('.//' + qn('c:externalData'))
    rid = 'rId1'
    if external is not None and external.get(qn('r:id')):
        rid = external.get(qn('r:id'))
    xml = etree.tostring(element, xml_declaration=True, encoding='UTF-8', standalone=True)
    workbook = graphic.chart.part.chart_workbook.xlsx_part.blob
    return xml, workbook, rid


def DocumentCapabilities(family=None, kind=None):
    """Which families are a native Office chart and which are a vector image.

    The records come from the same table ``SlideCapabilities`` reads. A
    native-chart row is a Word chart part. Every other row is a vector image,
    because that family has no native Office chart.
    """
    try:
        rows = _query_capabilities(family=family, kind=kind)
    except CapabilityError as error:
        detail = str(error).split(': ', 1)[1] if ': ' in str(error) else str(error)
        raise DocumentError(error.code, detail) from error
    built = []
    for row in rows:
        native = row['editability_class'] == 'native-chart'
        chartex = isinstance(row.get('representation'), str) and row['representation'].startswith('Office chartex')
        table = row['family'] in ('Boxes', 'Heatmap') and row['editability_class'] == 'editable-shapes'
        if chartex:
            placement = 'vector-image'
            reason = row['reason'] + ' The PowerPoint part is chartex. Word keeps the vector image.'
            office = None
            built.append({
                'family': row['family'],
                'kind': row['kind'],
                'placement': placement,
                'office_chart': office,
                'reason': reason,
                'conditions': list(row['conditions']),
            })
            continue
        if native:
            placement = 'native-chart'
            reason = row['reason']
            office = row['representation']
        elif table:
            placement = 'native-table'
            reason = 'supplied values are a Word table; Office has no chart type for this family'
            office = None
        else:
            placement = 'vector-image'
            reason = row['reason'] if row['editability_class'] == 'fallback-picture' else row['family'] + ' has no native Office chart equivalent'
            office = None
        built.append({
            'family': row['family'],
            'kind': row['kind'],
            'placement': placement,
            'office_chart': office,
            'reason': reason,
            'conditions': list(row['conditions']),
        })
    return built


def AddToDocument(component, DocumentParams, DocumentExportParams=None):
    """Place one chart in a .docx file as a native chart or a vector image."""
    ident = _component_id(component) if not isinstance(component, (str, Path)) else 'component'
    params = DocumentParams
    if not isinstance(params, globals()['DocumentParams']):
        raise DocumentError('DOCUMENT_TARGET', ident + ': DocumentParams requires DocumentParams(...)')
    options = DocumentExportParams
    if options is None:
        options = globals()['DocumentExportParams']()
    elif not isinstance(options, globals()['DocumentExportParams']):
        raise DocumentError('DOCUMENT_UNSUPPORTED', ident + ': DocumentExportParams requires DocumentExportParams(...)')
    pixels = _pixel_size(params.width, params.height)
    try:
        scene, info = vector_scene(component, pixels[0], pixels[1], title=options.title)
    except SlidesError as error:
        detail = str(error).split(': ', 1)[1] if ': ' in str(error) else str(error)
        raise DocumentError(error.code, detail) from error
    plan = info.get('plan')
    native = info['placement'] == 'native-chart'
    table = _word_table(plan) if plan and plan.get('family') in ('Boxes', 'Heatmap') and plan.get('mode') == 'shapes' else None
    if native:
        if not _count_numbers(plan):
            raise DocumentError('DOCUMENT_UNSUPPORTED', ident + ': chart has no finite supplied values')
        plan = dict(plan, title_draw=options.title, values=options.values)
        try:
            chart_xml, workbook, data_rid = harvest_office_chart(component, plan, params.width, params.height)
        except SlidesError as error:
            detail = str(error).split(': ', 1)[1] if ': ' in str(error) else str(error)
            raise DocumentError(error.code, detail) from error
        drawing = ('chart', chart_xml, workbook, data_rid)
    elif table is not None:
        drawing = ('table', table, None, None)
        plan = info.get('plan')
    else:
        if options.fallback == 'refuse':
            raise DocumentError('DOCUMENT_UNSUPPORTED', ident + ': ' + (info.get('reason') or 'no native Office chart'))
        svg = svg_bytes(scene, width_in=params.width / 914400, height_in=params.height / 914400)
        drawing = ('vector', svg, None, None)
        plan = info.get('plan')
    descr = options.alt_text or (plan.get('title') if options.title and plan and plan.get('title') else _describe(component, plan))
    descr = _xml_text(str(descr), ident, 'alt_text')
    name = 'PlotEngine:' + ident + (':chart' if native else ':table' if drawing[0] == 'table' else ':vector')
    caption = None
    if options.caption and plan and plan.get('caption'):
        caption = _xml_text(str(plan['caption']), ident, 'caption')
    raw, digest = _document(component) if getattr(component, 'to_spec', None) else (b'{}', hashlib.sha256(b'{}').hexdigest())
    package = _Package(Path(params.path))
    placed = package.add_drawing(
        index=params.index,
        width=params.width,
        height=params.height,
        name=name,
        descr=descr,
        drawing=drawing,
        caption=caption,
        sidecar=raw if options.sidecar else None,
    )
    package.save()
    exact = _count_numbers(plan) if plan and plan.get('mode') else list(scene.values)
    pptx_version = None
    try:
        import pptx
        pptx_version = pptx.__version__
    except ImportError:
        pptx_version = None
    from . import __version__
    return {
        'contract': DOCUMENT_CONTRACT,
        'engine': 'PlotEngine',
        'engine_version': __version__,
        'engine_commit': _engine_commit(),
        'executor': 'python',
        'python': platform.python_version(),
        'python_pptx': pptx_version,
        'component_id': ident,
        'component_kind': info['family'],
        'paragraph_index': params.index,
        'frame': {'width': params.width, 'height': params.height},
        'objects': [{
            'name': name,
            'kind': 'chart' if native else 'native-table' if drawing[0] == 'table' else 'vector-image',
            'editability_class': 'native-chart' if native else 'native-table' if drawing[0] == 'table' else 'vector-image',
            'office_chart': info.get('office_chart'),
            'representation': 'Word table of the supplied values' if drawing[0] == 'table' else info.get('representation'),
            'fallback_reason': None if native or drawing[0] == 'table' else info.get('reason'),
            'part': placed['part'],
            'series': None if not plan else len(plan.get('series') or []),
            'points': None if not plan or plan.get('mode') == 'shapes' else _plotted_points(plan),
        }],
        'editability': 'native' if native or drawing[0] == 'table' else 'vector-image',
        'numeric': {
            'exact_values': len(exact),
            'signed_zero': sum(1 for value in exact if _signed(value)),
            'missing': 0 if not plan else int(plan.get('missing') or 0),
            'workbook_exact': native,
        },
        'not_represented': list(info.get('not_represented') or []),
        'sidecar': {'part': placed.get('sidecar'), 'document_sha256': digest},
        'acceptance': {'claim': 'none', 'evidence': 'LibreOffice', 'note': _ACCEPTANCE},
    }


def _pixel_size(width_emu, height_emu):
    width = max(1, round(width_emu / 914400 * 192))
    height = max(1, round(height_emu / 914400 * 192))
    long_side = max(width, height)
    if long_side < 1600:
        factor = 1600 / long_side
        width = max(1, round(width * factor))
        height = max(1, round(height * factor))
    return width, height


class _Package:
    def __init__(self, path: Path):
        self.path = path
        self.parts = {}
        if path.exists() and not path.is_file():
            raise DocumentError('DOCUMENT_TARGET', 'document path is not a file')
        if path.is_file():
            if not zipfile.is_zipfile(path):
                raise DocumentError('DOCUMENT_TARGET', 'document is not a .docx package')
            with zipfile.ZipFile(path) as archive:
                for name in archive.namelist():
                    self.parts[name] = archive.read(name)
            if 'word/document.xml' not in self.parts:
                raise DocumentError('DOCUMENT_TARGET', 'document has no word/document.xml')
            self.existing = True
        else:
            self.existing = False
            self._seed()

    def _seed(self):
        self.parts['[Content_Types].xml'] = _xml(
            '<Types xmlns="%s">'
            '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
            '<Default Extension="xml" ContentType="application/xml"/>'
            '<Default Extension="xlsx" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"/>'
            '<Default Extension="svg" ContentType="image/svg+xml"/>'
            '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
            '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
            '<Override PartName="/word/settings.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.settings+xml"/>'
            '<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>'
            '<Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>'
            '</Types>' % _CT
        )
        self.parts['_rels/.rels'] = _xml(
            '<Relationships xmlns="%s">'
            '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
            '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>'
            '<Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>'
            '</Relationships>' % _REL
        )
        self.parts['word/styles.xml'] = _xml(
            '<w:styles xmlns:w="%s"><w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri"/></w:rPr></w:rPrDefault></w:docDefaults></w:styles>' % _W
        )
        self.parts['word/settings.xml'] = _xml('<w:settings xmlns:w="%s"><w:compat/></w:settings>' % _W)
        self.parts['docProps/core.xml'] = _xml(
            '<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:title>PlotEngine</dc:title><dc:creator>PlotEngine</dc:creator></cp:coreProperties>'
        )
        self.parts['docProps/app.xml'] = _xml(
            '<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties"><Application>PlotEngine</Application></Properties>'
        )
        self.parts['word/_rels/document.xml.rels'] = _xml(
            '<Relationships xmlns="%s">'
            '<Relationship Id="rId1" Type="%s" Target="styles.xml"/>'
            '<Relationship Id="rId2" Type="%s" Target="settings.xml"/>'
            '</Relationships>' % (_REL, _STYLES_REL, _SETTINGS_REL)
        )
        self.parts['word/document.xml'] = _xml(
            '<w:document xmlns:w="%s" xmlns:r="%s" xmlns:wp="%s" xmlns:a="%s" xmlns:c="%s" xmlns:pic="%s">'
            '<w:body><w:sectPr><w:pgSz w:w="12240" w:h="15840"/>'
            '<w:pgMar w:top="720" w:right="720" w:bottom="720" w:left="720" w:header="0" w:footer="0" w:gutter="0"/>'
            '</w:sectPr></w:body></w:document>' % (_W, _R, _WP, _A, _C, _PIC)
        )

    def add_drawing(self, *, index, width, height, name, descr, drawing, caption, sidecar):
        if not self.existing and index != 0:
            raise DocumentError('DOCUMENT_TARGET', 'a new document accepts index 0')
        document = etree.fromstring(self.parts['word/document.xml'])
        body = document.find(_q(_W, 'body'))
        paragraphs = [child for child in body if child.tag == _q(_W, 'p')]
        if index > len(paragraphs):
            raise DocumentError('DOCUMENT_TARGET', 'paragraph index is outside the document')
        rels = etree.fromstring(self.parts['word/_rels/document.xml.rels'])
        rid = _next_rid(rels)
        ident = _next_doc_id(document)
        if drawing[0] == 'table':
            paragraph = drawing[1]
            part = 'word/document.xml'
            graphic = None
        elif drawing[0] == 'chart':
            number = _next_number(self.parts, 'word/charts/chart', '.xml')
            chart_part = 'word/charts/chart%d.xml' % number
            book_part = 'word/embeddings/Microsoft_Excel_Worksheet%d.xlsx' % number
            self.parts[chart_part] = drawing[1]
            self.parts[book_part] = drawing[2]
            self.parts['word/charts/_rels/chart%d.xml.rels' % number] = _xml(
                '<Relationships xmlns="%s"><Relationship Id="%s" Type="%s" Target="../embeddings/Microsoft_Excel_Worksheet%d.xlsx"/></Relationships>' % (
                    _REL, _xml_attr(drawing[3]), _PACKAGE_REL, number,
                )
            )
            _override(self.parts, '/' + chart_part, 'application/vnd.openxmlformats-officedocument.drawingml.chart+xml')
            _relationship(rels, rid, _CHART_REL, 'charts/chart%d.xml' % number)
            graphic = _chart_drawing(ident, name, descr, width, height, rid)
            part = chart_part
        else:
            number = _next_number(self.parts, 'word/media/image', '.svg')
            media = 'word/media/image%d.svg' % number
            self.parts[media] = drawing[1]
            _default(self.parts, 'svg', 'image/svg+xml')
            _relationship(rels, rid, _IMAGE_REL, 'media/image%d.svg' % number)
            graphic = _svg_drawing(ident, name, descr, width, height, rid)
            part = media
        if graphic is not None:
            paragraph = etree.Element(_q(_W, 'p'))
            run = etree.SubElement(paragraph, _q(_W, 'r'))
            run.append(graphic)
        sect = body.find(_q(_W, 'sectPr'))
        if index == len(paragraphs):
            if sect is not None:
                sect.addprevious(paragraph)
            else:
                body.append(paragraph)
        else:
            paragraphs[index].addprevious(paragraph)
        if caption:
            extra = etree.Element(_q(_W, 'p'))
            text_run = etree.SubElement(extra, _q(_W, 'r'))
            node = etree.SubElement(text_run, _q(_W, 't'))
            node.text = caption
            paragraph.addnext(extra)
        if not self.existing:
            _fit_page(body, width, height)
        sidecar_part = None
        if sidecar is not None:
            sidecar_part = _add_sidecar(self.parts, rels, sidecar)
        self.parts['word/document.xml'] = etree.tostring(document, xml_declaration=True, encoding='UTF-8', standalone=True)
        self.parts['word/_rels/document.xml.rels'] = etree.tostring(rels, xml_declaration=True, encoding='UTF-8', standalone=True)
        return {'part': part, 'sidecar': sidecar_part}

    def save(self):
        self.path.parent.mkdir(parents=True, exist_ok=True)
        fd, tmp = tempfile.mkstemp(dir=self.path.parent, suffix='.docx.tmp')
        os.close(fd)
        try:
            with zipfile.ZipFile(tmp, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
                names = list(self.parts)
                if '[Content_Types].xml' in names:
                    names.remove('[Content_Types].xml')
                    names.insert(0, '[Content_Types].xml')
                for name in names:
                    archive.writestr(name, self.parts[name])
            os.replace(tmp, self.path)
        finally:
            if Path(tmp).exists():
                Path(tmp).unlink()


def _word_table(plan):
    """A Word table of the supplied box or heatmap values. Not a chart and not a picture."""
    if not isinstance(plan, dict) or plan.get('mode') != 'shapes':
        return None
    if plan.get('shape') == 'boxes':
        header = ['label', 'lower', 'q1', 'median', 'q3', 'upper', 'outliers']
        body = []
        for group in plan.get('groups') or []:
            outliers = group.get('outliers') or []
            body.append([
                cell_text(group.get('label'), 'exact'),
                cell_text(group.get('lower'), 'exact'),
                cell_text(group.get('q1'), 'exact'),
                cell_text(group.get('median'), 'exact'),
                cell_text(group.get('q3'), 'exact'),
                cell_text(group.get('upper'), 'exact'),
                ', '.join(cell_text(value, 'exact') for value in outliers),
            ])
        return _tbl(header, body, None)
    if plan.get('family') != 'Heatmap':
        return None
    columns = list(plan.get('columns') or [])
    rows = list(plan.get('rows') or [])
    if not columns or not rows:
        return None
    header = [''] + columns
    body = []
    fills = []
    for row in rows:
        cells = row.get('cells') or []
        body.append([row.get('header') or ''] + [cell_text(cell.get('value'), 'exact') for cell in cells])
        fills.append([None] + [cell.get('fill') for cell in cells])
    return _tbl(header, body, fills)


def _tbl(header, body, fills):
    table = etree.Element(_q(_W, 'tbl'))
    props = etree.SubElement(table, _q(_W, 'tblPr'))
    width = etree.SubElement(props, _q(_W, 'tblW'))
    width.set(_q(_W, 'w'), '5000')
    width.set(_q(_W, 'type'), 'pct')
    _tbl_row(table, header, None)
    for index, row in enumerate(body):
        shade = None if not fills else fills[index]
        _tbl_row(table, row, shade)
    return table


def _tbl_row(table, values, fills):
    row = etree.SubElement(table, _q(_W, 'tr'))
    for index, value in enumerate(values):
        cell = etree.SubElement(row, _q(_W, 'tc'))
        fill = None if not fills or index >= len(fills) else fills[index]
        if isinstance(fill, tuple) and len(fill) == 3:
            shade = etree.SubElement(etree.SubElement(cell, _q(_W, 'tcPr')), _q(_W, 'shd'))
            shade.set(_q(_W, 'val'), 'clear')
            shade.set(_q(_W, 'color'), 'auto')
            shade.set(_q(_W, 'fill'), '%02X%02X%02X' % tuple(int(channel) for channel in fill))
        paragraph = etree.SubElement(cell, _q(_W, 'p'))
        run = etree.SubElement(paragraph, _q(_W, 'r'))
        text = etree.SubElement(run, _q(_W, 't'))
        text.set('{http://www.w3.org/XML/1998/namespace}space', 'preserve')
        text.text = '' if value is None else str(value)
    return row


def _fit_page(body, width, height):
    sect = body.find(_q(_W, 'sectPr'))
    if sect is None:
        return
    page = sect.find(_q(_W, 'pgSz'))
    if page is None:
        page = etree.SubElement(sect, _q(_W, 'pgSz'))
    # EMU to twips: 914400 EMU = 1440 twips.
    page.set(_q(_W, 'w'), str(max(12240, int(width / 635) + 1440)))
    page.set(_q(_W, 'h'), str(max(15840, int(height / 635) + 1440)))


def _chart_drawing(ident, name, descr, width, height, rid):
    drawing = etree.Element(_q(_W, 'drawing'))
    inline = etree.SubElement(drawing, _q(_WP, 'inline'))
    for edge in ('distT', 'distB', 'distL', 'distR'):
        inline.set(edge, '0')
    extent = etree.SubElement(inline, _q(_WP, 'extent'))
    extent.set('cx', str(width))
    extent.set('cy', str(height))
    effect = etree.SubElement(inline, _q(_WP, 'effectExtent'))
    for edge in ('l', 't', 'r', 'b'):
        effect.set(edge, '0')
    doc = etree.SubElement(inline, _q(_WP, 'docPr'))
    doc.set('id', str(ident))
    doc.set('name', name)
    doc.set('descr', descr)
    frame = etree.SubElement(inline, _q(_WP, 'cNvGraphicFramePr'))
    locks = etree.SubElement(frame, _q(_A, 'graphicFrameLocks'))
    locks.set('noChangeAspect', '0')
    graphic = etree.SubElement(inline, _q(_A, 'graphic'))
    data = etree.SubElement(graphic, _q(_A, 'graphicData'))
    data.set('uri', _C)
    chart = etree.SubElement(data, _q(_C, 'chart'))
    chart.set(_q(_R, 'id'), rid)
    return drawing


def _svg_drawing(ident, name, descr, width, height, rid):
    drawing = etree.Element(_q(_W, 'drawing'))
    inline = etree.SubElement(drawing, _q(_WP, 'inline'))
    for edge in ('distT', 'distB', 'distL', 'distR'):
        inline.set(edge, '0')
    extent = etree.SubElement(inline, _q(_WP, 'extent'))
    extent.set('cx', str(width))
    extent.set('cy', str(height))
    effect = etree.SubElement(inline, _q(_WP, 'effectExtent'))
    for edge in ('l', 't', 'r', 'b'):
        effect.set(edge, '0')
    doc = etree.SubElement(inline, _q(_WP, 'docPr'))
    doc.set('id', str(ident))
    doc.set('name', name)
    doc.set('descr', descr)
    frame = etree.SubElement(inline, _q(_WP, 'cNvGraphicFramePr'))
    locks = etree.SubElement(frame, _q(_A, 'graphicFrameLocks'))
    locks.set('noChangeAspect', '0')
    graphic = etree.SubElement(inline, _q(_A, 'graphic'))
    data = etree.SubElement(graphic, _q(_A, 'graphicData'))
    data.set('uri', _PIC)
    pic = etree.SubElement(data, _q(_PIC, 'pic'))
    nv = etree.SubElement(pic, _q(_PIC, 'nvPicPr'))
    c_nv = etree.SubElement(nv, _q(_PIC, 'cNvPr'))
    c_nv.set('id', str(ident))
    c_nv.set('name', name)
    c_nv.set('descr', descr)
    etree.SubElement(nv, _q(_PIC, 'cNvPicPr'))
    fill = etree.SubElement(pic, _q(_PIC, 'blipFill'))
    blip = etree.SubElement(fill, _q(_A, 'blip'))
    blip.set(_q(_R, 'embed'), rid)
    etree.SubElement(etree.SubElement(fill, _q(_A, 'stretch')), _q(_A, 'fillRect'))
    props = etree.SubElement(pic, _q(_PIC, 'spPr'))
    xfrm = etree.SubElement(props, _q(_A, 'xfrm'))
    etree.SubElement(xfrm, _q(_A, 'off')).attrib.update({'x': '0', 'y': '0'})
    etree.SubElement(xfrm, _q(_A, 'ext')).attrib.update({'cx': str(width), 'cy': str(height)})
    geom = etree.SubElement(props, _q(_A, 'prstGeom'))
    geom.set('prst', 'rect')
    etree.SubElement(geom, _q(_A, 'avLst'))
    return drawing


def _add_sidecar(parts, rels, raw):
    import uuid
    number = _next_number(parts, 'customXml/item', '.xml')
    item = 'customXml/item%d.xml' % number
    props = 'customXml/itemProps%d.xml' % number
    escaped = json.dumps(raw.decode('utf-8')).encode('utf-8')
    parts[item] = (
        b'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        b'<plotengine:document contract="documents/1" xmlns:plotengine="https://github.com/AdrianAntico/PlotEngine/documents/1">'
        b'<plotengine:json>' + escaped + b'</plotengine:json></plotengine:document>'
    )
    parts[props] = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<ds:datastoreItem ds:itemID="{%s}" xmlns:ds="http://schemas.openxmlformats.org/officeDocument/2006/customXml"/>' % uuid.uuid4()
    ).encode('utf-8')
    _override(parts, '/' + props, 'application/vnd.openxmlformats-officedocument.customXmlProperties+xml')
    prop_rid = 'rId1'
    parts['customXml/_rels/item%d.xml.rels' % number] = _xml(
        '<Relationships xmlns="%s"><Relationship Id="%s" Type="%s" Target="itemProps%d.xml"/></Relationships>' % (
            _REL, prop_rid, _CUSTOM_PROPS_REL, number,
        )
    )
    _relationship(rels, _next_rid(rels), _CUSTOM_REL, '../customXml/item%d.xml' % number)
    return '/' + item


def _next_number(parts, prefix, suffix):
    number = 1
    while (prefix + '%d' % number + suffix) in parts:
        number += 1
    return number


def _next_rid(rels):
    used = {node.get('Id') for node in rels}
    number = 1
    while 'rId%d' % number in used:
        number += 1
    return 'rId%d' % number


def _next_doc_id(document):
    ids = []
    for node in document.iter():
        if node.tag in (_q(_WP, 'docPr'), _q(_PIC, 'cNvPr')) and str(node.get('id') or '').isdigit():
            ids.append(int(node.get('id')))
    return max(ids) + 1 if ids else 1


def _relationship(rels, rid, kind, target):
    node = etree.SubElement(rels, _q(_REL, 'Relationship'))
    node.set('Id', rid)
    node.set('Type', kind)
    node.set('Target', target)


def _override(parts, part_name, content_type):
    types = etree.fromstring(parts['[Content_Types].xml'])
    for node in types:
        if node.get('PartName') == part_name:
            return
    node = etree.SubElement(types, _q(_CT, 'Override'))
    node.set('PartName', part_name)
    node.set('ContentType', content_type)
    parts['[Content_Types].xml'] = etree.tostring(types, xml_declaration=True, encoding='UTF-8', standalone=True)


def _default(parts, extension, content_type):
    types = etree.fromstring(parts['[Content_Types].xml'])
    for node in types:
        if node.get('Extension') == extension:
            return
    node = etree.Element(_q(_CT, 'Default'))
    node.set('Extension', extension)
    node.set('ContentType', content_type)
    types.insert(0, node)
    parts['[Content_Types].xml'] = etree.tostring(types, xml_declaration=True, encoding='UTF-8', standalone=True)


def _q(namespace, name):
    return '{%s}%s' % (namespace, name)


def _xml(text):
    return ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' + text).encode('utf-8')


def _xml_attr(value):
    return (
        str(value)
        .replace('&', '&amp;')
        .replace('"', '&quot;')
        .replace('<', '&lt;')
    )


def _argument_text(text):
    if text is None:
        return None
    if isinstance(text, str) and text.startswith('@'):
        return Path(text[1:]).read_text(encoding='utf-8')
    return text


def _parse_options(text):
    text = _argument_text(text)
    if not text:
        return DocumentExportParams()
    payload = json.loads(text)
    if not isinstance(payload, dict):
        raise DocumentError('DOCUMENT_UNSUPPORTED', 'options JSON must be an object')
    allowed = {'fallback', 'title', 'caption', 'alt_text', 'values', 'sidecar'}
    unknown = set(payload) - allowed
    if unknown:
        raise DocumentError('DOCUMENT_UNSUPPORTED', 'unknown DocumentExportParams fields: ' + ', '.join(sorted(unknown)))
    return DocumentExportParams(**payload)


def main(argv=None):
    parser = argparse.ArgumentParser(prog='python -m plotengine.documents')
    parser.add_argument('command', choices=('add', 'capabilities', 'pdf'))
    parser.add_argument('--component', default=None)
    parser.add_argument('--target', default=None)
    parser.add_argument('--index', type=int, default=0)
    parser.add_argument('--width', type=int, default=None)
    parser.add_argument('--height', type=int, default=None)
    parser.add_argument('--title', action='store_true')
    parser.add_argument('--options', default=None)
    parser.add_argument('--family', default=None)
    parser.add_argument('--kind', default=None)
    args = parser.parse_args(argv)
    try:
        if args.command == 'capabilities':
            rows = DocumentCapabilities(family=args.family, kind=args.kind)
            json.dump(rows, sys.stdout, indent=2, sort_keys=True)
            sys.stdout.write('\n')
            return 0
        if not args.component or not args.target or args.width is None or args.height is None:
            print('DOCUMENT_TARGET: component, target, width and height are required', file=sys.stderr)
            return 1
        from .slides import _load_component
        chart = _load_component(Path(args.component))
        if args.command == 'pdf':
            manifest = SavePDF(chart, PDFParams(args.target, args.width, args.height, title=args.title))
        else:
            manifest = AddToDocument(
                chart,
                DocumentParams(args.target, args.index, args.width, args.height),
                DocumentExportParams=_parse_options(args.options),
            )
    except (DocumentError, PDFError, SlidesError) as error:
        print(str(error), file=sys.stderr)
        return 1
    json.dump(manifest, sys.stdout, indent=2, sort_keys=True)
    sys.stdout.write('\n')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
