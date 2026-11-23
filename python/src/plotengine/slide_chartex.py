"""Office 2016 chartex parts. PowerPoint acceptance is not claimed.

The chart XML carries the supplied values. Office lays out treemap, sunburst,
and funnel from that data. LibreOffice is checked separately and labelled as
LibreOffice evidence.
"""
from __future__ import annotations

import math
import zipfile
from io import BytesIO
from xml.sax.saxutils import escape

from pptx.opc.package import Part
from pptx.opc.packuri import PackURI

CX = 'http://schemas.microsoft.com/office/drawing/2014/chartex'
A = 'http://schemas.openxmlformats.org/drawingml/2006/main'
R = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships'
P = 'http://schemas.openxmlformats.org/presentationml/2006/main'
CHARTEX_REL = 'http://schemas.microsoft.com/office/2014/relationships/chartEx'
PACKAGE_REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/package'
IMAGE_REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/image'
CHARTEX_TYPE = 'application/vnd.ms-office.chartex+xml'
XLSX_TYPE = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
SVG_TYPE = 'image/svg+xml'
MC = 'http://schemas.openxmlformats.org/markup-compatibility/2006'
CX1 = 'http://schemas.microsoft.com/office/drawing/2015/9/8/chartex'

LAYOUTS = ('treemap', 'sunburst', 'funnel', 'boxWhisker', 'waterfall', 'paretoLine')


def number_text(value):
    """Chart-cache text. ``repr`` keeps ``-0.0``."""
    if isinstance(value, float):
        return repr(value)
    return str(value)


def _signed(value):
    return isinstance(value, float) and value == 0.0 and math.copysign(1.0, value) < 0


def _workbook_text(value):
    if _signed(value):
        return '-0'
    if isinstance(value, float):
        return repr(value)
    return str(value)


def _col(index):
    name = ''
    n = index + 1
    while n:
        n, rem = divmod(n - 1, 26)
        name = chr(65 + rem) + name
    return name


def chart_xml(plan):
    """One ``cx:chartSpace``. ``layout`` is an ``ST_SeriesLayout`` value."""
    layout = plan['layout']
    if layout not in LAYOUTS:
        raise ValueError('unsupported chartex layout ' + layout)
    levels = plan['levels']
    values = plan['chartex_values']
    count = len(values)
    depth = len(levels[0]) if levels else 1
    series_name = plan.get('series_name') or plan.get('family') or 'Series'
    value_type = 'size' if layout in ('treemap', 'sunburst') else 'val'
    value_col = _col(depth)
    parts = [
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
        f'<cx:chartSpace xmlns:cx="{CX}" xmlns:a="{A}" xmlns:r="{R}">',
        '<cx:chartData>',
        '<cx:externalData r:id="rId1" autoUpdate="0"/>',
        '<cx:data id="0">',
        '<cx:strDim type="cat">',
        f'<cx:f>Sheet1!$A$2:${_col(depth - 1)}${count + 1}</cx:f>',
    ]
    for level in range(depth):
        parts.append(f'<cx:lvl ptCount="{count}">')
        for index, path in enumerate(levels):
            parts.append(f'<cx:pt idx="{index}">{escape(path[level])}</cx:pt>')
        parts.append('</cx:lvl>')
    parts.append('</cx:strDim>')
    parts.append(f'<cx:numDim type="{value_type}">')
    parts.append(f'<cx:f>Sheet1!${value_col}$2:${value_col}${count + 1}</cx:f>')
    parts.append(f'<cx:lvl ptCount="{count}" formatCode="General">')
    for index, value in enumerate(values):
        parts.append(f'<cx:pt idx="{index}">{escape(number_text(value))}</cx:pt>')
    parts.append('</cx:lvl></cx:numDim></cx:data></cx:chartData>')
    parts.append('<cx:chart>')
    title = plan.get('title')
    if isinstance(title, str) and title:
        parts.append('<cx:title><cx:tx><cx:rich><a:bodyPr/><a:lstStyle/><a:p><a:r><a:t>')
        parts.append(escape(title))
        parts.append('</a:t></a:r></a:p></cx:rich></cx:tx></cx:title>')
    parts.append('<cx:plotArea><cx:plotAreaRegion>')
    parts.append(f'<cx:series layoutId="{layout}" uniqueId="{{B7E2C1A0-4D55-4A11-9C30-0A11CE000001}}">')
    parts.append('<cx:tx><cx:txData>')
    parts.append(f'<cx:f>Sheet1!${value_col}$1</cx:f><cx:v>{escape(series_name)}</cx:v>')
    parts.append('</cx:txData></cx:tx>')
    parts.append('<cx:dataId val="0"/>')
    if layout == 'treemap':
        parts.append('<cx:layoutPr><cx:parentLabelLayout val="overlapping"/></cx:layoutPr>')
    if layout == 'funnel':
        parts.append('<cx:axisId val="1"/>')
    parts.append('</cx:series></cx:plotAreaRegion>')
    if layout == 'funnel':
        parts.append('<cx:axis id="1"><cx:catScaling gapWidth="0.06"/><cx:tickLabels/></cx:axis>')
    parts.append('</cx:plotArea><cx:legend><cx:legendPos val="r"/></cx:legend></cx:chart></cx:chartSpace>')
    return ''.join(parts).encode('utf-8')


def workbook_bytes(plan):
    """Embedded sheet. Signed zero is the cell text ``-0``."""
    levels = plan['levels']
    values = plan['chartex_values']
    depth = len(levels[0]) if levels else 1
    headers = [f'Level{index + 1}' for index in range(depth)] + [plan.get('series_name') or 'Value']

    def cell(col, row, text, number=False):
        ref = f'{_col(col)}{row}'
        if number:
            return f'<c r="{ref}"><v>{escape(text)}</v></c>'
        return f'<c r="{ref}" t="inlineStr"><is><t>{escape(text)}</t></is></c>'

    rows = ['<row r="1">' + ''.join(cell(i, 1, header) for i, header in enumerate(headers)) + '</row>']
    for index, (path, value) in enumerate(zip(levels, values)):
        row_number = index + 2
        bits = [cell(level, row_number, path[level]) for level in range(depth)]
        bits.append(cell(depth, row_number, _workbook_text(value), number=True))
        rows.append(f'<row r="{row_number}">' + ''.join(bits) + '</row>')
    sheet = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        f'<sheetData>{"".join(rows)}</sheetData></worksheet>'
    )
    content_types = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Default Extension="xml" ContentType="application/xml"/>
<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
</Types>'''
    rels = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>'''
    workbook = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
<sheets><sheet name="Sheet1" sheetId="1" r:id="rId1"/></sheets></workbook>'''
    workbook_rels = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
</Relationships>'''
    blob = BytesIO()
    with zipfile.ZipFile(blob, 'w', compression=zipfile.ZIP_DEFLATED) as package:
        package.writestr('[Content_Types].xml', content_types)
        package.writestr('_rels/.rels', rels)
        package.writestr('xl/workbook.xml', workbook)
        package.writestr('xl/_rels/workbook.xml.rels', workbook_rels)
        package.writestr('xl/worksheets/sheet1.xml', sheet)
    return blob.getvalue()


def _next_id(slide):
    ids = []
    for node in slide._element.iter():
        if node.tag.endswith('cNvPr') and node.get('id', '').isdigit():
            ids.append(int(node.get('id')))
    return max(ids or [1]) + 1


def _fallback_svg(chart, frame):
    """Vector image of the supplied values. Readers that skip chartex draw this."""
    from .vector_scene import svg_bytes, vector_scene
    width_px = max(320, int(frame.width / 9525))
    height_px = max(180, int(frame.height / 9525))
    scene, _info = vector_scene(chart, width_px, height_px)
    return svg_bytes(scene, width_in=frame.width / 914400, height_in=frame.height / 914400)


def add_chartex(slide, plan, frame, chart):
    """Add one chartex frame and a picture fallback. Return the chart cNvPr id.

    ``mc:Choice Requires="cx1"`` holds the chartex graphic frame. ``cx1`` is
    the Office chartex feature namespace and is ``mc:Ignorable``. ``mc:Fallback``
    is the vector image of the supplied values, so a reader that does not
    understand chartex still draws the picture.
    """
    from lxml import etree
    package = slide.part.package
    chart_name = package.next_partname('/ppt/charts/chartEx%d.xml')
    book_name = package.next_partname('/ppt/embeddings/plotengine-chartex%d.xlsx')
    image_name = package.next_partname('/ppt/media/plotengine-chartex%d.svg')
    chart_part = Part(chart_name, CHARTEX_TYPE, package, chart_xml(plan))
    book_part = Part(book_name, XLSX_TYPE, package, workbook_bytes(plan))
    image_part = Part(image_name, SVG_TYPE, package, _fallback_svg(chart, frame))
    chart_part.relate_to(book_part, PACKAGE_REL)
    chart_rid = slide.part.relate_to(chart_part, CHARTEX_REL)
    image_rid = slide.part.relate_to(image_part, IMAGE_REL)
    shape_id = _next_id(slide)
    picture_id = shape_id + 1
    name = 'PlotEngine:' + plan.get('component', 'chart') + ':chart'
    left, top, width, height = int(frame.left), int(frame.top), int(frame.width), int(frame.height)
    frame_elm = etree.fromstring(f'''<p:graphicFrame xmlns:p="{P}" xmlns:a="{A}" xmlns:r="{R}" xmlns:cx="{CX}">
<p:nvGraphicFramePr><p:cNvPr id="{shape_id}" name="{escape(name)}"/>
<p:cNvGraphicFramePr/><p:nvPr/></p:nvGraphicFramePr>
<p:xfrm><a:off x="{left}" y="{top}"/>
<a:ext cx="{width}" cy="{height}"/></p:xfrm>
<a:graphic><a:graphicData uri="{CX}"><cx:chart r:id="{chart_rid}"/></a:graphicData></a:graphic>
</p:graphicFrame>''')
    picture = etree.fromstring(f'''<p:pic xmlns:p="{P}" xmlns:a="{A}" xmlns:r="{R}">
<p:nvPicPr><p:cNvPr id="{picture_id}" name="{escape(name + ':fallback')}"/>
<p:cNvPicPr><a:picLocks noChangeAspect="1"/></p:cNvPicPr><p:nvPr/></p:nvPicPr>
<p:blipFill><a:blip r:embed="{image_rid}"/><a:stretch><a:fillRect/></a:stretch></p:blipFill>
<p:spPr><a:xfrm><a:off x="{left}" y="{top}"/><a:ext cx="{width}" cy="{height}"/></a:xfrm>
<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr>
</p:pic>''')
    alternate = etree.Element('{%s}AlternateContent' % MC, nsmap={'mc': MC, 'cx1': CX1})
    alternate.set('{%s}Ignorable' % MC, 'cx1')
    choice = etree.SubElement(alternate, '{%s}Choice' % MC)
    choice.set('Requires', 'cx1')
    choice.append(frame_elm)
    fallback = etree.SubElement(alternate, '{%s}Fallback' % MC)
    fallback.append(picture)
    sp_tree = slide._element.find('.//' + '{%s}spTree' % P)
    sp_tree.append(alternate)
    return shape_id
