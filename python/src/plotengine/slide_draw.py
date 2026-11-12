"""python-pptx shapes and small lxml chart patches. Not a chart renderer."""
from __future__ import annotations

import math

from .slide_capabilities import TABLE_AXIS_LIMIT, TABLE_CELL_LIMIT, GRID_CELL_LIMIT

A_NS = 'http://schemas.openxmlformats.org/drawingml/2006/main'
C_NS = 'http://schemas.openxmlformats.org/drawingml/2006/chart'
P_NS = 'http://schemas.openxmlformats.org/presentationml/2006/main'
SHEET_NS = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'


def _qn(ns, tag):
    return '{%s}%s' % (ns, tag)


def _rgb(shape_fill, color):
    from pptx.dml.color import RGBColor
    shape_fill.solid()
    shape_fill.fore_color.rgb = RGBColor(*color)


def _line(shape, color, width_pt=1.25):
    from pptx.dml.color import RGBColor
    from pptx.util import Pt
    shape.line.color.rgb = RGBColor(*color)
    shape.line.width = Pt(width_pt)


def _text(shape, text, size=10):
    from pptx.util import Pt
    shape.text_frame.text = '' if text is None else str(text)
    shape.text_frame.word_wrap = True
    if shape.text_frame.paragraphs:
        shape.text_frame.paragraphs[0].font.size = Pt(size)


def set_guides(shape, pairs):
    """Write raw DrawingML adjustment guides. python-pptx normalises by 100000."""
    from lxml import etree
    geom = shape._element.find('.//' + _qn(A_NS, 'prstGeom'))
    guides = geom.find(_qn(A_NS, 'avLst'))
    if guides is None:
        guides = etree.SubElement(geom, _qn(A_NS, 'avLst'))
    else:
        for child in list(guides):
            guides.remove(child)
    for name, value in pairs:
        guide = etree.SubElement(guides, _qn(A_NS, 'gd'))
        guide.set('name', name)
        guide.set('fmla', 'val %d' % int(value))


def _deg(value):
    return int(round((value % 360.0) * 60000))


def _name(ident, *parts):
    return 'PlotEngine:' + ident + ':' + ':'.join(str(part) for part in parts)


def _token(text, index):
    raw = '' if text is None else str(text)
    safe = ''.join(char if char.isalnum() or char in '-_.' else '_' for char in raw)[:48]
    return safe or ('g%d' % index)


def cell_text(value, mode):
    if value is None:
        return ''
    if isinstance(value, bool):
        return ''
    if isinstance(value, float):
        return repr(value)
    if isinstance(value, int):
        return str(value)
    return str(value)


def _scale_color(value, scale):
    if value is None or scale is None:
        return (238, 238, 238)
    stops = scale.get('stops') or ((36, 88, 166),)
    if scale.get('kind') == 'piecewise':
        categories = scale.get('categories') or []
        try:
            index = categories.index(value)
        except ValueError:
            index = 0
        return stops[index % len(stops)]
    low = scale.get('min')
    high = scale.get('max')
    if not isinstance(value, (int, float)) or isinstance(value, bool):
        return stops[0]
    if low is None or high is None or high == low:
        position = 0.0
    else:
        position = (float(value) - float(low)) / (float(high) - float(low))
    position = max(0.0, min(1.0, position))
    if len(stops) == 1:
        return stops[0]
    slot = position * (len(stops) - 1)
    index = min(int(slot), len(stops) - 2)
    mix = slot - index
    left, right = stops[index], stops[index + 1]
    return tuple(int(round(left[channel] * (1 - mix) + right[channel] * mix)) for channel in range(3))


def draw(slide, plan, frame, ident, *, values='display'):
    kind = plan.get('shape')
    if kind == 'boxes':
        return _boxes(slide, plan, frame, ident)
    if kind == 'forest':
        return _forest(slide, plan, frame, ident)
    if kind in ('table', 'grid'):
        return _heat(slide, plan, frame, ident, values, grid=kind == 'grid')
    if kind == 'rose':
        return _rose(slide, plan, frame, ident)
    if kind == 'funnel':
        return _funnel(slide, plan, frame, ident)
    if kind == 'polar-bars':
        return _polar_bars(slide, plan, frame, ident)
    if kind == 'polar-line':
        return _polar_marks(slide, plan, frame, ident, connected=True)
    if kind == 'polar-scatter':
        return _polar_marks(slide, plan, frame, ident, connected=False)
    if kind == 'parallel':
        return _parallel(slide, plan, frame, ident)
    if kind == 'ternary':
        return _ternary(slide, plan, frame, ident)
    if kind == 'vectors':
        return _vectors(slide, plan, frame, ident)
    if kind == 'gauge':
        return _gauge(slide, plan, frame, ident)
    return []


def _boxes(slide, plan, frame, ident):
    from pptx.enum.shapes import MSO_CONNECTOR, MSO_SHAPE
    from pptx.util import Emu
    groups = plan['groups']
    numbers = [value for group in groups for value in (group['lower'], group['q1'], group['median'], group['q3'], group['upper'])]
    numbers += [value for group in groups for value in group['outliers']]
    finite = [value for value in numbers if isinstance(value, (int, float)) and not isinstance(value, bool)]
    low = min(finite) if finite else 0.0
    high = max(finite) if finite else 1.0
    if low == high:
        low -= 1.0
        high += 1.0
    span = high - low
    axis_low = low - span * 0.08
    axis_high = high + span * 0.08
    left = frame.left + int(frame.width * 0.16)
    right = frame.left + frame.width - int(frame.width * 0.04)
    top = frame.top + int(frame.height * 0.08)
    bottom = frame.top + frame.height - int(frame.height * 0.18)
    height = max(bottom - top, 1)

    def y_of(value):
        return int(round(bottom - (float(value) - axis_low) / (axis_high - axis_low) * height))

    fill = plan.get('fill') or (36, 88, 166)
    ink = plan.get('ink') or (20, 37, 61)
    shapes = []
    axis = slide.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, Emu(left), Emu(top), Emu(left), Emu(bottom))
    axis.name = _name(ident, 'box', 'axis', 'line')
    _line(axis, ink, 1.0)
    shapes.append(axis)
    for tick_value in (low, high):
        tick_y = y_of(tick_value)
        tick = slide.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, Emu(left - 60000), Emu(tick_y), Emu(left), Emu(tick_y))
        tick.name = _name(ident, 'box', 'axis', 'tick')
        _line(tick, ink, 1.0)
        shapes.append(tick)
        label = slide.shapes.add_textbox(Emu(frame.left), Emu(tick_y - 80000), Emu(left - frame.left - 40000), Emu(160000))
        label.name = _name(ident, 'box', 'axis', 'tick-label')
        _text(label, cell_text(tick_value, 'exact'), 9)
        shapes.append(label)
    count = max(len(groups), 1)
    slot = (right - left) / count
    box_width = max(int(slot * 0.42), 40000)
    for index, group in enumerate(groups):
        token = _token(group['label'], index)
        center = int(left + slot * (index + 0.5))
        summary = 'label=%s; lower=%s; q1=%s; median=%s; q3=%s; upper=%s' % (
            group['label'], cell_text(group['lower'], 'exact'), cell_text(group['q1'], 'exact'),
            cell_text(group['median'], 'exact'), cell_text(group['q3'], 'exact'), cell_text(group['upper'], 'exact'),
        )
        q1, q3 = y_of(group['q1']), y_of(group['q3'])
        rect_top, rect_bottom = min(q1, q3), max(q1, q3)
        rect_height = max(rect_bottom - rect_top, 1)
        box = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Emu(center - box_width // 2), Emu(rect_top), Emu(box_width), Emu(rect_height))
        box.name = _name(ident, 'box', token, 'iqr')
        _rgb(box.fill, fill)
        _line(box, ink, 1.25)
        _text(box, '', 8)
        shapes.append((box, summary))
        segments = {
            'median': (center - box_width // 2, y_of(group['median']), center + box_width // 2, y_of(group['median'])),
            'whisker-hi': (center, y_of(group['q3']), center, y_of(group['upper'])),
            'whisker-lo': (center, y_of(group['q1']), center, y_of(group['lower'])),
            'cap-hi': (center - box_width // 4, y_of(group['upper']), center + box_width // 4, y_of(group['upper'])),
            'cap-lo': (center - box_width // 4, y_of(group['lower']), center + box_width // 4, y_of(group['lower'])),
        }
        for role, coords in segments.items():
            line = slide.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, Emu(coords[0]), Emu(coords[1]), Emu(coords[2]), Emu(coords[3]))
            line.name = _name(ident, 'box', token, role)
            _line(line, ink, 1.5 if role == 'median' else 1.15)
            shapes.append((line, summary))
        for outlier in group['outliers']:
            mark = slide.shapes.add_shape(MSO_SHAPE.OVAL, Emu(center - 50000), Emu(y_of(outlier) - 50000), Emu(100000), Emu(100000))
            mark.name = _name(ident, 'box', token, 'outlier')
            _rgb(mark.fill, ink)
            _line(mark, ink, 0.75)
            shapes.append((mark, summary + '; outlier=' + cell_text(outlier, 'exact')))
        caption = slide.shapes.add_textbox(Emu(int(center - slot / 2)), Emu(bottom + 20000), Emu(int(slot)), Emu(frame.top + frame.height - bottom - 30000))
        caption.name = _name(ident, 'box', token, 'label')
        _text(caption, str(group['label']), 10)
        shapes.append((caption, summary))
    return _finish_described(shapes)


def _finish_described(shapes):
    ready = []
    for item in shapes:
        if isinstance(item, tuple):
            shape, descr = item
            node = shape._element.find('.//' + _qn(P_NS, 'cNvPr'))
            if node is not None and descr:
                node.set('descr', descr)
            ready.append(shape)
        else:
            ready.append(item)
    return ready


def _forest(slide, plan, frame, ident):
    from pptx.enum.shapes import MSO_CONNECTOR, MSO_SHAPE
    from pptx.util import Emu
    rows = plan['rows']
    numbers = []
    for row in rows:
        for key in ('estimate', 'lower', 'upper'):
            number = row[key]
            if isinstance(number, (int, float)) and not isinstance(number, bool):
                numbers.append(float(number))
    if isinstance(plan.get('reference'), (int, float)) and not isinstance(plan.get('reference'), bool):
        numbers.append(float(plan['reference']))
    low = min(numbers) if numbers else 0.0
    high = max(numbers) if numbers else 1.0
    if low == high:
        low -= 1.0
        high += 1.0
    pad = (high - low) * 0.08
    low -= pad
    high += pad
    left = frame.left + int(frame.width * 0.22)
    right = frame.left + frame.width - int(frame.width * 0.06)
    top = frame.top + int(frame.height * 0.08)
    bottom = frame.top + frame.height - int(frame.height * 0.08)

    def x_of(value):
        return int(round(left + (float(value) - low) / (high - low) * (right - left)))

    shapes = []
    ink = plan.get('ink') or (36, 88, 166)
    count = max(len(rows), 1)
    for index, row in enumerate(rows):
        y = int(top + (index + 0.5) * (bottom - top) / count)
        token = _token(row['label'], index)
        summary = 'label=%s; estimate=%s; lower=%s; upper=%s' % (
            row['label'], cell_text(row['estimate'], 'exact'), cell_text(row['lower'], 'exact'), cell_text(row['upper'], 'exact'),
        )
        if row['lower'] is not None and row['upper'] is not None:
            line = slide.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, Emu(x_of(row['lower'])), Emu(y), Emu(x_of(row['upper'])), Emu(y))
            line.name = _name(ident, 'forest', token, 'interval')
            _line(line, ink, 1.5)
            shapes.append((line, summary))
        mark = slide.shapes.add_shape(MSO_SHAPE.OVAL, Emu(x_of(row['estimate']) - 50000), Emu(y - 50000), Emu(100000), Emu(100000))
        mark.name = _name(ident, 'forest', token, 'estimate')
        _rgb(mark.fill, plan.get('fill') or ink)
        _line(mark, ink, 0.75)
        shapes.append((mark, summary))
        label = slide.shapes.add_textbox(Emu(frame.left), Emu(y - 80000), Emu(left - frame.left - 40000), Emu(160000))
        label.name = _name(ident, 'forest', token, 'label')
        _text(label, str(row['label']), 10)
        shapes.append((label, summary))
    if isinstance(plan.get('reference'), (int, float)) and not isinstance(plan.get('reference'), bool):
        x = x_of(plan['reference'])
        line = slide.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, Emu(x), Emu(top), Emu(x), Emu(bottom))
        line.name = _name(ident, 'forest', 'reference', cell_text(plan['reference'], 'exact'))
        _line(line, (100, 116, 139), 1.25)
        shapes.append((line, 'reference=' + cell_text(plan['reference'], 'exact')))
    return _finish_described(shapes)


def _heat(slide, plan, frame, ident, values, *, grid):
    from pptx.enum.shapes import MSO_SHAPE
    from pptx.util import Emu
    columns = plan['columns']
    rows = plan['rows']
    shapes = []
    legend_height = int(frame.height * 0.12)
    body_height = frame.height - legend_height
    if not grid:
        table_shape = slide.shapes.add_table(len(rows) + 1, len(columns) + 1, Emu(frame.left), Emu(frame.top), Emu(frame.width), Emu(body_height))
        table_shape.name = _name(ident, 'table')
        table = table_shape.table
        table.cell(0, 0).text = ''
        for column, name in enumerate(columns):
            table.cell(0, column + 1).text = '' if name is None else str(name)
        for row_index, row in enumerate(rows):
            table.cell(row_index + 1, 0).text = '' if row['header'] is None else str(row['header'])
            for column, cell in enumerate(row['cells']):
                target = table.cell(row_index + 1, column + 1)
                target.text = cell_text(cell['value'], values)
                _rgb(target.fill, cell['fill'])
        node = table_shape._element.find('.//' + _qn(P_NS, 'cNvPr'))
        if node is not None:
            node.set('descr', plan.get('descr') or 'native table, cell fill = colour scale')
        shapes.append(table_shape)
    else:
        width = max(frame.width // max(len(columns), 1), 1)
        height = max(body_height // max(len(rows), 1), 1)
        for row_index, row in enumerate(rows):
            for column, cell in enumerate(row['cells']):
                mark = slide.shapes.add_shape(
                    MSO_SHAPE.RECTANGLE,
                    Emu(frame.left + column * width),
                    Emu(frame.top + row_index * height),
                    Emu(width),
                    Emu(height),
                )
                mark.name = _name(ident, 'cell', _token(row['header'], row_index), _token(columns[column], column))
                _rgb(mark.fill, cell['fill'])
                _line(mark, (255, 255, 255), 0.5)
                _text(mark, cell_text(cell['value'], values), 8)
                shapes.append(mark)
    legend_top = frame.top + body_height
    swatches = plan.get('legend') or []
    if swatches:
        swatch_width = max(frame.width // len(swatches), 1)
        for index, swatch in enumerate(swatches):
            mark = slide.shapes.add_shape(
                MSO_SHAPE.RECTANGLE,
                Emu(frame.left + index * swatch_width),
                Emu(legend_top),
                Emu(int(swatch_width * 0.35)),
                Emu(int(legend_height * 0.45)),
            )
            mark.name = _name(ident, 'legend', index)
            _rgb(mark.fill, swatch['fill'])
            _line(mark, swatch['fill'], 0.5)
            shapes.append(mark)
            label = slide.shapes.add_textbox(
                Emu(frame.left + index * swatch_width + int(swatch_width * 0.38)),
                Emu(legend_top),
                Emu(int(swatch_width * 0.6)),
                Emu(legend_height),
            )
            label.name = _name(ident, 'legend-label', index)
            _text(label, swatch['text'], 9)
            shapes.append(label)
    return shapes


def _rose(slide, plan, frame, ident):
    from pptx.enum.shapes import MSO_SHAPE
    from pptx.util import Emu
    wedges = plan['wedges']
    radius = int(min(frame.width, frame.height) * 0.36)
    center_x = frame.left + frame.width // 2
    center_y = frame.top + int(frame.height * 0.46)
    shapes = []
    for index, wedge in enumerate(wedges):
        outer = max(int(radius * wedge['outer']), 1)
        shape_type = MSO_SHAPE.BLOCK_ARC if wedge['inner'] > 0 else MSO_SHAPE.PIE
        mark = slide.shapes.add_shape(shape_type, Emu(center_x - outer), Emu(center_y - outer), Emu(outer * 2), Emu(outer * 2))
        mark.name = _name(ident, 'rose', _token(wedge['label'], index))
        if wedge['inner'] > 0:
            set_guides(mark, (
                ('adj1', _deg(wedge['start'])),
                ('adj2', _deg(wedge['end'])),
                ('adj3', int(round(wedge['inner'] / wedge['outer'] * 50000))),
            ))
        else:
            set_guides(mark, (('adj1', _deg(wedge['start'])), ('adj2', _deg(wedge['end']))))
        _rgb(mark.fill, wedge['fill'])
        _line(mark, (255, 255, 255), 1.0)
        node = mark._element.find('.//' + _qn(P_NS, 'cNvPr'))
        if node is not None:
            node.set('descr', 'label=%s; value=%s; roseType=%s' % (wedge['label'], cell_text(wedge['value'], 'exact'), plan.get('rose_type')))
        shapes.append(mark)
        bisector = math.radians((wedge['start'] + wedge['span'] / 2) % 360)
        label_r = outer + int(radius * 0.08)
        # PowerPoint degrees are clockwise from the positive x-axis.
        label_x = center_x + int(label_r * math.cos(bisector))
        label_y = center_y + int(label_r * math.sin(bisector))
        label = slide.shapes.add_textbox(Emu(label_x - 280000), Emu(label_y - 80000), Emu(560000), Emu(180000))
        label.name = _name(ident, 'rose-label', _token(wedge['label'], index))
        _text(label, '%s\n%s' % (wedge['label'], cell_text(wedge['value'], 'exact')), 10)
        shapes.append(label)
    return shapes


def _funnel(slide, plan, frame, ident):
    from pptx.enum.shapes import MSO_SHAPE
    from pptx.util import Emu
    stages = plan['stages']
    count = max(len(stages), 1)
    content_left = frame.left + int(frame.width * 0.18)
    content_width = int(frame.width * 0.64)
    gap = max(int(frame.height * 8 / 460), 20000)
    item_height = max((frame.height - gap * (count - 1)) // count, 1)
    shapes = []
    for index, stage in enumerate(stages):
        top_width = max(int(content_width * stage['top']), 1)
        bottom_width = max(int(content_width * stage['bottom']), 1)
        wider = max(top_width, bottom_width)
        narrower = min(top_width, bottom_width)
        align = plan.get('align') or 'center'
        if align == 'left':
            box_left = content_left
        elif align == 'right':
            box_left = content_left + content_width - wider
        else:
            box_left = content_left + (content_width - wider) // 2
        top = frame.top + index * (item_height + gap)
        mark = slide.shapes.add_shape(MSO_SHAPE.NON_ISOSCELES_TRAPEZOID, Emu(box_left), Emu(top), Emu(wider), Emu(item_height))
        mark.name = _name(ident, 'funnel', _token(stage['label'], index))
        inset = wider - narrower
        short = min(wider, item_height) or 1
        if align == 'left':
            left_inset, right_inset = 0, inset
        elif align == 'right':
            left_inset, right_inset = inset, 0
        else:
            left_inset, right_inset = inset // 2, inset - inset // 2
        # The preset's full edge is the bottom. Flip when the visual top is wider.
        flip = top_width > bottom_width
        transform = mark._element.find('.//' + _qn(A_NS, 'xfrm'))
        if transform is not None and flip:
            transform.set('flipV', '1')
            left_inset, right_inset = right_inset, left_inset
        maximum = int(50000 * wider / short)
        adj1 = min(int(round(left_inset / short * 100000)), maximum)
        adj2 = min(int(round(right_inset / short * 100000)), maximum)
        set_guides(mark, (('adj1', adj1), ('adj2', adj2)))
        _rgb(mark.fill, stage['fill'])
        _line(mark, (255, 255, 255), 1.0)
        _text(mark, '%s\n%s' % (stage['label'], cell_text(stage['value'], 'exact')), 11)
        node = mark._element.find('.//' + _qn(P_NS, 'cNvPr'))
        if node is not None:
            node.set('descr', 'label=%s; value=%s; sort=%s' % (stage['label'], cell_text(stage['value'], 'exact'), plan.get('sort')))
        shapes.append(mark)
    return shapes


def _polar_point(center_x, center_y, radius, angle):
    radians = math.radians(angle)
    return (
        int(center_x + radius * math.sin(radians)),
        int(center_y - radius * math.cos(radians)),
    )


def _polar_bars(slide, plan, frame, ident):
    from pptx.enum.shapes import MSO_SHAPE
    from pptx.util import Emu
    radius = int(min(frame.width, frame.height) * 0.38)
    center_x = frame.left + frame.width // 2
    center_y = frame.top + frame.height // 2
    shapes = []
    for index, bar in enumerate(plan['bars']):
        outer = max(int(radius * bar['radius']), 1)
        mark = slide.shapes.add_shape(MSO_SHAPE.BLOCK_ARC, Emu(center_x - outer), Emu(center_y - outer), Emu(outer * 2), Emu(outer * 2))
        mark.name = _name(ident, 'polar-bar', index)
        start = bar['angle'] - bar['span'] / 2
        end = bar['angle'] + bar['span'] / 2
        # Screen angle 0 is the top. PowerPoint 0 is the positive x-axis, clockwise.
        set_guides(mark, (('adj1', _deg(start + 270)), ('adj2', _deg(end + 270)), ('adj3', 0)))
        _rgb(mark.fill, bar['fill'])
        _line(mark, (255, 255, 255), 0.75)
        node = mark._element.find('.//' + _qn(P_NS, 'cNvPr'))
        if node is not None:
            node.set('descr', 'angle=%s; radius=%s; span=%s' % (cell_text(bar['angle_value'], 'exact'), cell_text(bar['radius_value'], 'exact'), bar['span']))
        shapes.append(mark)
    for index, label in enumerate(plan.get('angle_labels') or []):
        x, y = _polar_point(center_x, center_y, int(radius * 1.08), label['angle'])
        box = slide.shapes.add_textbox(Emu(x - 200000), Emu(y - 70000), Emu(400000), Emu(140000))
        box.name = _name(ident, 'angle-label', index)
        _text(box, label['text'], 9)
        shapes.append(box)
    return shapes


def _polar_marks(slide, plan, frame, ident, *, connected):
    from pptx.enum.shapes import MSO_SHAPE
    from pptx.util import Emu
    radius = int(min(frame.width, frame.height) * 0.38)
    center_x = frame.left + frame.width // 2
    center_y = frame.top + frame.height // 2
    points = []
    for mark in plan['points']:
        points.append(_polar_point(center_x, center_y, max(int(radius * mark['radius']), 0), mark['angle']))
    shapes = []
    if connected and len(points) >= 2:
        builder = slide.shapes.build_freeform(points[0][0], points[0][1])
        builder.add_line_segments(points[1:], close=False)
        line = builder.convert_to_shape()
        line.name = _name(ident, 'polar-line', 'path')
        _line(line, plan.get('ink') or (36, 88, 166), 1.5)
        try:
            line.fill.background()
        except (AttributeError, ValueError):
            pass
        shapes.append(line)
    diameter = int(plan.get('marker') or 120000)
    for index, (point, source) in enumerate(zip(points, plan['points'])):
        oval = slide.shapes.add_shape(MSO_SHAPE.OVAL, Emu(point[0] - diameter // 2), Emu(point[1] - diameter // 2), Emu(diameter), Emu(diameter))
        oval.name = _name(ident, 'polar-point', index)
        _rgb(oval.fill, plan.get('fill') or (36, 88, 166))
        _line(oval, plan.get('ink') or (20, 37, 61), 0.75)
        node = oval._element.find('.//' + _qn(P_NS, 'cNvPr'))
        if node is not None:
            node.set('descr', 'angle=%s; radius=%s' % (cell_text(source['angle_value'], 'exact'), cell_text(source['radius_value'], 'exact')))
        shapes.append(oval)
    return shapes


def _parallel(slide, plan, frame, ident):
    from pptx.enum.shapes import MSO_CONNECTOR
    from pptx.util import Emu
    axes = plan['axes']
    count = max(len(axes), 1)
    left = frame.left + int(frame.width * 0.08)
    right = frame.left + frame.width - int(frame.width * 0.06)
    top = frame.top + int(frame.height * 0.16)
    bottom = frame.top + frame.height - int(frame.height * 0.1)
    shapes = []
    centers = []
    ink = plan.get('ink') or (20, 37, 61)
    for index, axis in enumerate(axes):
        x = int(left + (right - left) * index / max(count - 1, 1))
        centers.append(x)
        line = slide.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, Emu(x), Emu(top), Emu(x), Emu(bottom))
        line.name = _name(ident, 'parallel-axis', _token(axis['name'], index))
        _line(line, ink, 1.0)
        shapes.append(line)
        title = slide.shapes.add_textbox(Emu(x - 300000), Emu(frame.top), Emu(600000), Emu(top - frame.top))
        title.name = _name(ident, 'parallel-axis-label', _token(axis['name'], index))
        _text(title, str(axis['name']), 10)
        shapes.append(title)
        for tick_index, tick in enumerate(axis['ticks']):
            y = int(bottom - tick['position'] * (bottom - top))
            label = slide.shapes.add_textbox(Emu(x - 280000), Emu(y - 60000), Emu(260000), Emu(120000))
            label.name = _name(ident, 'parallel-tick', index, tick_index)
            _text(label, tick['text'], 8)
            shapes.append(label)
    palette = plan.get('palette') or ((36, 88, 166),)
    for index, row in enumerate(plan['lines']):
        coords = []
        for axis_index, position in row['points']:
            x = centers[axis_index]
            y = int(bottom - position * (bottom - top))
            coords.append((x, y))
        if len(coords) < 2:
            continue
        builder = slide.shapes.build_freeform(coords[0][0], coords[0][1])
        builder.add_line_segments(coords[1:], close=False)
        line = builder.convert_to_shape()
        line.name = _name(ident, 'parallel-row', index)
        _line(line, palette[index % len(palette)], 1.25)
        try:
            line.fill.background()
        except (AttributeError, ValueError):
            pass
        node = line._element.find('.//' + _qn(P_NS, 'cNvPr'))
        if node is not None:
            node.set('descr', row['descr'])
        shapes.append(line)
    return shapes


def _ternary(slide, plan, frame, ident):
    from pptx.enum.shapes import MSO_SHAPE
    from pptx.util import Emu
    height = math.sqrt(3) / 2
    side = int(min(frame.width * 0.72, frame.height * 0.72 / height))
    origin_x = frame.left + (frame.width - side) // 2
    origin_y = frame.top + frame.height - int(frame.height * 0.16)
    def project(x_value, y_value):
        return origin_x + int(x_value * side), origin_y - int(y_value / height * side * height)
    corners = [project(0, 0), project(1, 0), project(0.5, height), project(0, 0)]
    builder = slide.shapes.build_freeform(corners[0][0], corners[0][1])
    builder.add_line_segments(corners[1:], close=True)
    triangle = builder.convert_to_shape()
    triangle.name = _name(ident, 'ternary', 'frame')
    _line(triangle, plan.get('ink') or (20, 37, 61), 1.25)
    try:
        triangle.fill.background()
    except (AttributeError, ValueError):
        pass
    shapes = [triangle]
    labels = plan.get('labels') or ['a', 'b', 'c']
    for index, (corner, label) in enumerate(zip(corners[:3], labels)):
        box = slide.shapes.add_textbox(Emu(corner[0] - 200000), Emu(corner[1] - 40000), Emu(400000), Emu(120000))
        box.name = _name(ident, 'ternary-label', index)
        _text(box, str(label), 11)
        shapes.append(box)
    for index, point in enumerate(plan['points']):
        x, y = project(point['x'], point['y'])
        mark = slide.shapes.add_shape(MSO_SHAPE.OVAL, Emu(x - 50000), Emu(y - 50000), Emu(100000), Emu(100000))
        mark.name = _name(ident, 'ternary-point', _token(point.get('name'), index))
        _rgb(mark.fill, plan.get('fill') or (36, 88, 166))
        _line(mark, plan.get('ink') or (20, 37, 61), 0.75)
        node = mark._element.find('.//' + _qn(P_NS, 'cNvPr'))
        if node is not None:
            node.set('descr', 'a=%s; b=%s; c=%s' % (cell_text(point['a'], 'exact'), cell_text(point['b'], 'exact'), cell_text(point['c'], 'exact')))
        shapes.append(mark)
    return shapes


def _vectors(slide, plan, frame, ident):
    from lxml import etree
    from pptx.enum.shapes import MSO_CONNECTOR
    from pptx.util import Emu
    left = frame.left + int(frame.width * 0.12)
    right = frame.left + frame.width - int(frame.width * 0.06)
    top = frame.top + int(frame.height * 0.1)
    bottom = frame.top + frame.height - int(frame.height * 0.12)
    x_span = plan['xmax'] - plan['xmin'] or 1
    y_span = plan['ymax'] - plan['ymin'] or 1

    def locate(x_value, y_value):
        return (
            int(left + (x_value - plan['xmin']) / x_span * (right - left)),
            int(bottom - (y_value - plan['ymin']) / y_span * (bottom - top)),
        )

    shapes = []
    ink = plan.get('ink') or (36, 88, 166)
    for index, vector in enumerate(plan['vectors']):
        x1, y1 = locate(vector['x'], vector['y'])
        x2, y2 = locate(vector['xend'], vector['yend'])
        if x1 == x2 and y1 == y2:
            x2 += 1
        line = slide.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, Emu(x1), Emu(y1), Emu(x2), Emu(y2))
        line.name = _name(ident, 'vector', _token(vector.get('name'), index))
        _line(line, ink, 1.35)
        stroke = line._element.find('.//' + _qn(A_NS, 'ln'))
        if stroke is not None:
            tail = etree.SubElement(stroke, _qn(A_NS, 'tailEnd'))
            tail.set('type', 'triangle')
        node = line._element.find('.//' + _qn(P_NS, 'cNvPr'))
        if node is not None:
            node.set('descr', 'x=%s; y=%s; xend=%s; yend=%s' % (
                cell_text(vector['x'], 'exact'), cell_text(vector['y'], 'exact'),
                cell_text(vector['xend'], 'exact'), cell_text(vector['yend'], 'exact'),
            ))
        shapes.append(line)
    return shapes


def _gauge(slide, plan, frame, ident):
    from pptx.enum.shapes import MSO_CONNECTOR, MSO_SHAPE
    from pptx.util import Emu
    radius = int(min(frame.width, frame.height) * 0.34)
    center_x = frame.left + frame.width // 2
    center_y = frame.top + int(frame.height * 0.58)
    low, high, value = plan['min'], plan['max'], plan['value']
    fraction = 0.0 if high == low else (value - low) / (high - low)
    fraction = max(0.0, min(1.0, fraction))
    # Mathematical angles: 210° to -30°, clockwise across the top. PowerPoint is clockwise from east.
    start = 150.0
    sweep = 240.0
    value_end = start + sweep * fraction
    shapes = []
    track = slide.shapes.add_shape(MSO_SHAPE.BLOCK_ARC, Emu(center_x - radius), Emu(center_y - radius), Emu(radius * 2), Emu(radius * 2))
    track.name = _name(ident, 'gauge', 'track')
    set_guides(track, (('adj1', _deg(start)), ('adj2', _deg(start + sweep)), ('adj3', 36000)))
    _rgb(track.fill, (220, 226, 232))
    _line(track, (220, 226, 232), 0.5)
    shapes.append(track)
    arc = slide.shapes.add_shape(MSO_SHAPE.BLOCK_ARC, Emu(center_x - radius), Emu(center_y - radius), Emu(radius * 2), Emu(radius * 2))
    arc.name = _name(ident, 'gauge', 'value')
    set_guides(arc, (('adj1', _deg(start)), ('adj2', _deg(value_end)), ('adj3', 36000)))
    _rgb(arc.fill, plan.get('fill') or (36, 88, 166))
    _line(arc, plan.get('fill') or (36, 88, 166), 0.5)
    node = arc._element.find('.//' + _qn(P_NS, 'cNvPr'))
    if node is not None:
        node.set('descr', 'value=%s; min=%s; max=%s' % (cell_text(value, 'exact'), cell_text(low, 'exact'), cell_text(high, 'exact')))
    shapes.append(arc)
    radians = math.radians(210 - 240 * fraction)
    tip_x = int(center_x + radius * 0.72 * math.cos(radians))
    tip_y = int(center_y - radius * 0.72 * math.sin(radians))
    needle = slide.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, Emu(center_x), Emu(center_y), Emu(tip_x), Emu(tip_y))
    needle.name = _name(ident, 'gauge', 'needle')
    _line(needle, plan.get('ink') or (20, 37, 61), 1.75)
    shapes.append(needle)
    readout = slide.shapes.add_textbox(Emu(center_x - 500000), Emu(center_y - int(radius * 0.15)), Emu(1000000), Emu(220000))
    readout.name = _name(ident, 'gauge', 'text')
    _text(readout, cell_text(value, 'exact'), 16)
    shapes.append(readout)
    if plan.get('label'):
        caption = slide.shapes.add_textbox(Emu(center_x - 700000), Emu(center_y + int(radius * 0.2)), Emu(1400000), Emu(180000))
        caption.name = _name(ident, 'gauge', 'label')
        _text(caption, str(plan['label']), 12)
        shapes.append(caption)
    return shapes


def heat_mode(rows, columns):
    cells = rows * columns
    if cells > GRID_CELL_LIMIT:
        return 'fallback'
    if rows > TABLE_AXIS_LIMIT or columns > TABLE_AXIS_LIMIT or cells > TABLE_CELL_LIMIT:
        return 'grid'
    return 'table'


def patch_chart(chart, plan):
    if plan.get('stock'):
        _stock(chart, plan)
    if plan.get('combo'):
        _combo(chart, plan)
    if plan.get('err_bars'):
        _error_bars(chart, plan)
    if plan.get('references'):
        _dash_references(chart, plan)
    if plan.get('point_fills'):
        _point_fills(chart, plan)
    if plan.get('row_labels'):
        _row_labels(chart, plan)


def _stock(chart, plan):
    from lxml import etree
    plot = chart._element.find('.//' + _qn(C_NS, 'plotArea'))
    line = plot.find(_qn(C_NS, 'lineChart'))
    stock = etree.Element(_qn(C_NS, 'stockChart'))
    for series in list(line.findall(_qn(C_NS, 'ser'))):
        for tag in ('marker', 'smooth'):
            for node in series.findall(_qn(C_NS, tag)):
                series.remove(node)
        props = etree.Element(_qn(C_NS, 'spPr'))
        stroke = etree.SubElement(props, _qn(A_NS, 'ln'))
        stroke.set('w', '19050')
        etree.SubElement(stroke, _qn(A_NS, 'noFill'))
        title = series.find(_qn(C_NS, 'tx'))
        if title is not None:
            title.addnext(props)
        else:
            series.insert(0, props)
        marker = etree.Element(_qn(C_NS, 'marker'))
        etree.SubElement(marker, _qn(C_NS, 'symbol')).set('val', 'none')
        props.addnext(marker)
        stock.append(series)
    etree.SubElement(stock, _qn(C_NS, 'hiLowLines'))
    bars = etree.SubElement(stock, _qn(C_NS, 'upDownBars'))
    etree.SubElement(bars, _qn(C_NS, 'gapWidth')).set('val', '150')
    _bar_fill(etree.SubElement(bars, _qn(C_NS, 'upBars')), plan.get('rise') or (18, 140, 131))
    _bar_fill(etree.SubElement(bars, _qn(C_NS, 'downBars')), plan.get('fall') or (229, 139, 66))
    for axis in line.findall(_qn(C_NS, 'axId')):
        stock.append(axis)
    line.addprevious(stock)
    plot.remove(line)


def _bar_fill(node, color):
    from lxml import etree
    props = etree.SubElement(node, _qn(C_NS, 'spPr'))
    solid = etree.SubElement(props, _qn(A_NS, 'solidFill'))
    rgb = etree.SubElement(solid, _qn(A_NS, 'srgbClr'))
    rgb.set('val', '%02X%02X%02X' % tuple(color))


def _combo(chart, plan):
    from lxml import etree
    plot = chart._element.find('.//' + _qn(C_NS, 'plotArea'))
    bar = plot.find(_qn(C_NS, 'barChart'))
    if bar is None:
        return
    line = etree.Element(_qn(C_NS, 'lineChart'))
    etree.SubElement(line, _qn(C_NS, 'grouping')).set('val', 'standard')
    vary = etree.SubElement(line, _qn(C_NS, 'varyColors'))
    vary.set('val', '0')
    plots = plan.get('series_plots') or []
    for index, series in enumerate(list(bar.findall(_qn(C_NS, 'ser')))):
        if index >= len(plots) or plots[index] != 'line':
            continue
        for tag in ('invertIfNegative', 'pictureOptions', 'shape'):
            for node in series.findall(_qn(C_NS, tag)):
                series.remove(node)
        marker = series.find(_qn(C_NS, 'marker'))
        if marker is None:
            marker = etree.Element(_qn(C_NS, 'marker'))
            symbol = etree.SubElement(marker, _qn(C_NS, 'symbol'))
            symbol.set('val', 'none')
            props = series.find(_qn(C_NS, 'spPr'))
            if props is not None:
                props.addnext(marker)
            else:
                series.append(marker)
        line.append(series)
    for axis in bar.findall(_qn(C_NS, 'axId')):
        copied = etree.Element(_qn(C_NS, 'axId'))
        copied.set('val', axis.get('val'))
        line.append(copied)
    bar.addnext(line)


def _error_bars(chart, plan):
    from lxml import etree
    series = chart._element.find('.//' + _qn(C_NS, 'ser'))
    if series is None:
        return
    bars = etree.Element(_qn(C_NS, 'errBars'))
    etree.SubElement(bars, _qn(C_NS, 'errDir')).set('val', 'x')
    etree.SubElement(bars, _qn(C_NS, 'errBarType')).set('val', 'both')
    etree.SubElement(bars, _qn(C_NS, 'errValType')).set('val', 'cust')
    etree.SubElement(bars, _qn(C_NS, 'noEndCap')).set('val', '0')
    _num_lit(bars, 'plus', plan['err_plus'])
    _num_lit(bars, 'minus', plan['err_minus'])
    value = series.find(_qn(C_NS, 'xVal'))
    if value is None:
        value = series.find(_qn(C_NS, 'val'))
    if value is not None:
        value.addprevious(bars)
    else:
        series.append(bars)
    _append_workbook(chart, plan.get('err_workbook') or [])


def _num_lit(parent, tag, values):
    from lxml import etree
    node = etree.SubElement(parent, _qn(C_NS, tag))
    literal = etree.SubElement(node, _qn(C_NS, 'numLit'))
    etree.SubElement(literal, _qn(C_NS, 'formatCode')).text = 'General'
    etree.SubElement(literal, _qn(C_NS, 'ptCount')).set('val', str(len(values)))
    for index, value in enumerate(values):
        point = etree.SubElement(literal, _qn(C_NS, 'pt'))
        point.set('idx', str(index))
        etree.SubElement(point, _qn(C_NS, 'v')).text = _number_text(value)


def _number_text(value):
    number = float(value)
    if number == 0.0 and math.copysign(1.0, number) < 0:
        return '-0.0'
    return repr(number if isinstance(value, float) else number)


def _append_workbook(chart, values):
    if not values:
        return
    import zipfile
    from io import BytesIO
    from lxml import etree
    workbook = chart.part.chart_workbook
    blob = workbook.xlsx_part.blob
    source = zipfile.ZipFile(BytesIO(blob))
    sheet_name = next(name for name in source.namelist() if name.startswith('xl/worksheets/sheet'))
    root = etree.parse(BytesIO(source.read(sheet_name)))
    sheet = root.getroot()
    used = 0
    max_row = 0
    for cell in sheet.findall('.//' + _qn(SHEET_NS, 'c')):
        ref = cell.get('r') or ''
        letters = ''.join(char for char in ref if char.isalpha())
        used = max(used, _column_index(letters))
    for row in sheet.findall('.//' + _qn(SHEET_NS, 'row')):
        if str(row.get('r') or '').isdigit():
            max_row = max(max_row, int(row.get('r')))
    data = sheet.find(_qn(SHEET_NS, 'sheetData'))
    column = used + 1
    for offset, value in enumerate(values):
        row_index = max_row + 1 + offset
        row = etree.SubElement(data, _qn(SHEET_NS, 'row'))
        row.set('r', str(row_index))
        cell = etree.SubElement(row, _qn(SHEET_NS, 'c'))
        cell.set('r', _column_name(column) + str(row_index))
        text = _number_text(value)
        etree.SubElement(cell, _qn(SHEET_NS, 'v')).text = '-0' if text == '-0.0' else text
    payload = BytesIO()
    with zipfile.ZipFile(payload, 'w', compression=zipfile.ZIP_DEFLATED) as target:
        for info in source.infolist():
            data = source.read(info.filename)
            if info.filename == sheet_name:
                data = etree.tostring(root, xml_declaration=True, encoding='UTF-8', standalone=True)
            target.writestr(info, data)
    workbook.update_from_xlsx_blob(payload.getvalue())


def _column_index(letters):
    value = 0
    for char in letters:
        value = value * 26 + (ord(char.upper()) - 64)
    return value


def _column_name(index):
    letters = ''
    while index:
        index, remainder = divmod(index - 1, 26)
        letters = chr(65 + remainder) + letters
    return letters


def _dash_references(chart, plan):
    from lxml import etree
    names = set(plan.get('references') or [])
    for series in chart._element.findall('.//' + _qn(C_NS, 'ser')):
        text = ''.join(node.text or '' for node in series.findall('.//' + _qn(C_NS, 'v')))
        title = series.find(_qn(C_NS, 'tx'))
        label = ''.join(title.itertext()) if title is not None else ''
        if not any(label.startswith(name) or name in label for name in names):
            continue
        props = series.find(_qn(C_NS, 'spPr'))
        if props is None:
            props = etree.Element(_qn(C_NS, 'spPr'))
            title = series.find(_qn(C_NS, 'tx'))
            if title is not None:
                title.addnext(props)
            else:
                series.append(props)
        stroke = props.find(_qn(A_NS, 'ln'))
        if stroke is None:
            stroke = etree.SubElement(props, _qn(A_NS, 'ln'))
        dash = stroke.find(_qn(A_NS, 'prstDash'))
        if dash is None:
            dash = etree.SubElement(stroke, _qn(A_NS, 'prstDash'))
        dash.set('val', 'dash')


def _point_fills(chart, plan):
    from pptx.dml.color import RGBColor
    fills = plan.get('point_fills') or []
    for series, colors in zip(chart.plots[0].series, fills):
        for point, color in zip(series.points, colors):
            if not color:
                continue
            point.format.fill.solid()
            point.format.fill.fore_color.rgb = RGBColor(*color)


def _row_labels(chart, plan):
    from lxml import etree
    labels = plan.get('row_labels') or []
    plot = chart.plots[0]._element
    holder = plot.find(_qn(C_NS, 'dLbls'))
    if holder is None:
        holder = etree.SubElement(plot, _qn(C_NS, 'dLbls'))
    for index, text in enumerate(labels):
        if text is None:
            continue
        label = etree.SubElement(holder, _qn(C_NS, 'dLbl'))
        etree.SubElement(label, _qn(C_NS, 'idx')).set('val', str(index))
        rich_parent = etree.SubElement(label, _qn(C_NS, 'tx'))
        rich = etree.SubElement(rich_parent, _qn(C_NS, 'rich'))
        etree.SubElement(rich, _qn(A_NS, 'bodyPr'))
        etree.SubElement(rich, _qn(A_NS, 'lstStyle'))
        paragraph = etree.SubElement(rich, _qn(A_NS, 'p'))
        run = etree.SubElement(paragraph, _qn(A_NS, 'r'))
        etree.SubElement(run, _qn(A_NS, 't')).text = str(text)
        for flag in ('showLegendKey', 'showVal', 'showCatName', 'showSerName', 'showPercent'):
            etree.SubElement(label, _qn(C_NS, flag)).set('val', '0')
