"""Vector drawing of a PlotEngine chart.

Office chart XML is not built here. ``documents.harvest_office_chart`` is the
chart-part writer. This module draws the same planned geometry as PDF paths
and as the SVG used when a chart has no native Office equivalent.
"""
from __future__ import annotations

import math

from .slides import (
    SlidesError,
    _cache_values,
    _component_id,
    _composition_reason,
    _family_name,
    _frame_of,
    _plan_native,
    _resolve_family,
)

_PALETTE = (
    (36, 88, 166),
    (18, 140, 131),
    (229, 139, 66),
    (176, 74, 90),
    (92, 107, 140),
    (47, 110, 72),
)


class Scene:
    """Drawing operations in a top-left, y-down coordinate space."""

    def __init__(self, width, height):
        self.width = float(width)
        self.height = float(height)
        self.ops = []
        self.values = []

    def rect(self, x, y, w, h, fill=None, stroke=None, sw=1):
        self.ops.append({'op': 'rect', 'x': x, 'y': y, 'w': w, 'h': h, 'fill': fill, 'stroke': stroke, 'sw': sw})

    def line(self, points, stroke, sw=1.25):
        if len(points) >= 2:
            self.ops.append({'op': 'line', 'points': list(points), 'stroke': stroke, 'sw': sw})

    def polygon(self, points, fill=None, stroke=None, sw=1):
        if len(points) >= 3:
            self.ops.append({'op': 'polygon', 'points': list(points), 'fill': fill, 'stroke': stroke, 'sw': sw})

    def circle(self, x, y, r, fill=None, stroke=None, sw=1):
        if r > 0:
            self.ops.append({'op': 'circle', 'x': x, 'y': y, 'r': r, 'fill': fill, 'stroke': stroke, 'sw': sw})

    def text(self, x, y, text, size, fill=(30, 41, 59), anchor='start'):
        if text is None or text == '':
            return
        self.ops.append({
            'op': 'text', 'x': x, 'y': y, 'text': str(text), 'size': size, 'fill': fill, 'anchor': anchor,
        })


def _rgb(value):
    if isinstance(value, (list, tuple)) and len(value) >= 3:
        try:
            return tuple(int(channel) for channel in value[:3])
        except (TypeError, ValueError):
            return None
    return None


def _series_color(style, index):
    return _rgb((style or {}).get('color')) or _PALETTE[index % len(_PALETTE)]


def _finite(value):
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        return None
    if isinstance(value, float) and not math.isfinite(value):
        return None
    return float(value)


def _exact_values(plan, frame):
    if plan and plan.get('mode'):
        try:
            return list(_cache_values(plan))
        except (KeyError, TypeError):
            pass
    cache = (plan or {}).get('cache')
    if cache:
        return list(cache)
    values = []
    if frame is None:
        return values
    for name in frame.columns:
        column = frame[name]
        if not column.dtype.is_numeric():
            continue
        for item in column.to_list():
            if isinstance(item, bool):
                continue
            if isinstance(item, float) or isinstance(item, int):
                values.append(item if isinstance(item, float) else float(item))
    return values


def _text_of(value):
    if isinstance(value, float):
        return repr(value)
    if value is None:
        return ''
    return str(value)


def _value_text(value):
    """The supplied number as text. Signed zero and binary64 stay intact."""
    if isinstance(value, bool) or value is None:
        return ''
    if isinstance(value, float):
        return repr(value)
    if isinstance(value, int):
        return str(value)
    return _text_of(value)


def _paint_value(scene, x, y, value, size, anchor='middle'):
    text = _value_text(value)
    if text:
        scene.text(x, y, text, max(8.0, size * 0.72), anchor=anchor)


def vector_scene(chart, width, height, *, title=False):
    """Draw ``chart`` into a scene of ``width`` by ``height`` units.

    Returns ``(scene, info)``. ``info['placement']`` is ``native-chart`` when
    Office has a chart type for this chart, and ``vector-image`` otherwise.
    """
    scene = Scene(width, height)
    scene.rect(0, 0, width, height, fill=(255, 255, 255))
    family = _resolve_family(chart) if not getattr(chart, 'charts', None) else _family_name(chart)
    if getattr(chart, 'charts', None):
        reason = _composition_reason(chart)
        _notice(scene, family, reason)
        scene.values = []
        return scene, _info(chart, family, 'vector-image', None, reason, ['a composition is not one native chart'], None, 'vector notice')
    try:
        decision, detail = _plan_native(chart)
    except SlidesError:
        raise
    plan = detail if decision == 'native' and isinstance(detail, dict) else None
    frame = _frame_of(chart)
    scene.values = _exact_values(plan, frame)
    placement = 'native-chart' if plan and plan.get('mode') in ('category', 'xy', 'bubble') and plan.get('editability_class', 'native-chart') != 'editable-shapes' else 'vector-image'
    office_chart = None
    reason = None
    representation = None
    notes = list((plan or {}).get('not_represented') or [])
    if placement == 'native-chart':
        office_chart = plan.get('pptx_type') or plan.get('chart')
        representation = plan.get('representation') or office_chart
        _draw_planned(scene, plan, title=title)
    elif plan and plan.get('mode') == 'chartex':
        reason = 'static chart shapes of the supplied values for a reader without chartex'
        representation = plan.get('layout') or 'chartex'
        _draw_chartex_shapes(scene, chart, plan, title=title)
        notes = list(notes) + [reason]
    elif plan and plan.get('mode') == 'shapes':
        reason = plan.get('family', family) + ' has no native Office chart equivalent'
        representation = plan.get('representation') or plan.get('shape')
        _draw_shapes(scene, plan, title=title)
        if 'interactive layout is not an Office chart' not in notes:
            notes.append('interactive layout is not an Office chart')
    else:
        reason = detail if isinstance(detail, str) else family + ' has no native Office chart equivalent'
        representation = 'vector table of the supplied values'
        _draw_table(scene, chart, frame, reason, title=title)
        notes = list(_info_notes()) + [reason, 'the interactive layout is not drawn; the vector image shows the supplied values']
    return scene, _info(chart, (plan or {}).get('family') or family, placement, office_chart, reason, notes, plan, representation)


def _info(chart, family, placement, office_chart, reason, notes, plan, representation):
    return {
        'component_id': _component_id(chart),
        'family': family,
        'placement': placement,
        'office_chart': office_chart,
        'reason': reason,
        'not_represented': notes,
        'plan': plan,
        'representation': representation,
    }


def _info_notes():
    return ['tooltip', 'brush selection', 'animation', 'data zoom', 'toolbox']


def _notice(scene, family, reason):
    scene.text(24, 28, family, max(16, scene.width / 40), anchor='start')
    scene.text(24, 56, reason, max(12, scene.width / 70), fill=(71, 85, 105))


def _font(scene):
    return max(11.0, min(22.0, scene.width / 70.0))


def _draw_planned(scene, plan, *, title):
    chart = plan.get('chart') or ''
    if chart in ('PIE', 'DOUGHNUT'):
        _pie(scene, plan, title=title)
        return
    if str(chart).startswith('RADAR'):
        _radar(scene, plan, title=title)
        return
    if plan.get('mode') == 'category':
        _category(scene, plan, title=title)
        return
    _xy(scene, plan, title=title)


def _margins(scene, plan, *, title, legend):
    size = _font(scene)
    top = size * (3.2 if title and plan.get('title') else 1.4)
    bottom = size * (3.6 if plan.get('x_title') else 2.8)
    left = size * (4.6 if plan.get('y_title') else 3.6)
    right = size * (8.5 if legend else 1.4)
    return left, top, max(10.0, scene.width - left - right), max(10.0, scene.height - top - bottom), size


def _legend(scene, names, colors, x, y, size):
    cursor = y
    for name, color in zip(names, colors):
        scene.rect(x, cursor, size, size * 0.7, fill=color)
        scene.text(x + size * 1.3, cursor, str(name), size * 0.85, anchor='start')
        cursor += size * 1.35


def _scale(low, high, start, length, value):
    if high == low:
        return start
    return start + (float(value) - low) / (high - low) * length


def _span(values, *, zero):
    finite = [float(value) for value in values if _finite(value) is not None]
    if not finite:
        return 0.0, 1.0
    low, high = min(finite), max(finite)
    if zero:
        low, high = min(low, 0.0), max(high, 0.0)
    if low == high:
        pad = 1.0 if low == 0 else abs(low) * 0.08
        return low - pad, high + pad
    pad = (high - low) * 0.06
    if zero:
        if low < 0:
            low -= pad
        if high > 0:
            high += pad
        return low, high
    return low - pad, high + pad


def _category(scene, plan, *, title):
    series = plan.get('series') or []
    cats = [str(item) for item in plan.get('categories') or []]
    if not cats and series:
        cats = [str(index + 1) for index in range(len(series[0].get('values') or []))]
    names = [entry.get('name') or ('Series %d' % (index + 1)) for index, entry in enumerate(series)]
    colors = [_series_color(entry.get('style'), index) for index, entry in enumerate(series)]
    left, top, width, height, size = _margins(scene, plan, title=title, legend=len(series) > 1)
    if title and plan.get('title'):
        scene.text(left, size * 0.4, plan['title'], size * 1.15)
    if len(series) > 1:
        _legend(scene, names, colors, left + width + size * 0.6, top, size)
    chart = str(plan.get('chart') or '')
    horizontal = chart.startswith('BAR_')
    stacked = 'STACKED' in chart
    percent = '100' in chart
    kind = 'area' if chart.startswith('AREA') else 'line' if chart.startswith('LINE') else 'column'
    columns = []
    labeled = []
    for entry in series:
        values = list(entry.get('values') or [])
        if len(values) < len(cats):
            values.extend([None] * (len(cats) - len(values)))
        columns.append(values[:len(cats)])
        labeled.append(bool((entry.get('style') or {}).get('labels')))
    supplied = [list(column) for column in columns]
    if percent:
        scaled = []
        for row in zip(*columns) if columns else []:
            total = sum(abs(float(value)) for value in row if _finite(value) is not None) or 1.0
            scaled.append([None if _finite(value) is None else float(value) / total * 100.0 for value in row])
        columns = [list(item) for item in zip(*scaled)] if scaled else columns
        low, high = 0.0, 100.0
    elif stacked:
        totals = []
        for row in zip(*columns) if columns else []:
            pos = sum(float(value) for value in row if _finite(value) is not None and float(value) > 0)
            neg = sum(float(value) for value in row if _finite(value) is not None and float(value) < 0)
            totals.extend((pos, neg))
        low, high = _span(totals, zero=True)
    else:
        flat = [value for column in columns for value in column]
        low, high = _span(flat, zero=kind != 'line')
    scene.rect(left, top, width, height, fill=None, stroke=(226, 232, 240), sw=1)
    if plan.get('y_title') and not horizontal:
        scene.text(size * 0.35, top + height / 2, plan['y_title'], size * 0.8, anchor='start')
    if plan.get('x_title'):
        scene.text(left + width / 2, top + height + size * 2.2, plan['x_title'], size * 0.8, anchor='middle')
    count = max(len(cats), 1)
    if kind == 'column' and not horizontal:
        _columns(scene, columns, cats, colors, left, top, width, height, low, high, stacked, size, supplied, labeled)
    elif kind == 'column' and horizontal:
        _bars(scene, columns, cats, colors, left, top, width, height, low, high, stacked, size, supplied, labeled)
    else:
        _lines(scene, columns, cats, colors, series, left, top, width, height, low, high, size, area=kind == 'area', chart_name=chart, supplied=supplied, labeled=labeled)
    _axis_labels(scene, cats, left, top, width, height, size, horizontal=horizontal)


def _columns(scene, columns, cats, colors, left, top, width, height, low, high, stacked, size, supplied, labeled):
    count = max(len(cats), 1)
    slot = width / count
    groups = max(len(columns), 1)
    baseline = _scale(low, high, top + height, -height, 0.0)
    for index in range(count):
        if stacked:
            pos = baseline
            neg = baseline
            band = slot * 0.62
            x = left + index * slot + (slot - band) / 2
            for series_index, column in enumerate(columns):
                value = column[index] if index < len(column) else None
                if _finite(value) is None:
                    continue
                y1 = _scale(low, high, top + height, -height, float(value))
                if float(value) >= 0:
                    scene.rect(x, y1, band, pos - y1, fill=colors[series_index])
                    if labeled[series_index]:
                        _paint_value(scene, x + band / 2, y1 - size, _at(supplied, series_index, index, value), size)
                    pos = y1
                else:
                    scene.rect(x, neg, band, y1 - neg, fill=colors[series_index])
                    if labeled[series_index]:
                        _paint_value(scene, x + band / 2, y1, _at(supplied, series_index, index, value), size)
                    neg = y1
        else:
            band = slot * 0.72 / groups
            for series_index, column in enumerate(columns):
                value = column[index] if index < len(column) else None
                if _finite(value) is None:
                    continue
                y1 = _scale(low, high, top + height, -height, float(value))
                x = left + index * slot + slot * 0.14 + series_index * band
                y, h = (y1, baseline - y1) if float(value) >= 0 else (baseline, y1 - baseline)
                scene.rect(x, y, band * 0.9, h, fill=colors[series_index])
                if labeled[series_index]:
                    label_y = y - size if float(value) >= 0 else y + h
                    _paint_value(scene, x + band * 0.45, label_y, _at(supplied, series_index, index, value), size)


def _bars(scene, columns, cats, colors, left, top, width, height, low, high, stacked, size, supplied, labeled):
    count = max(len(cats), 1)
    slot = height / count
    groups = max(len(columns), 1)
    baseline = _scale(low, high, left, width, 0.0)
    for index in range(count):
        if stacked:
            pos = baseline
            neg = baseline
            band = slot * 0.62
            y = top + index * slot + (slot - band) / 2
            for series_index, column in enumerate(columns):
                value = column[index] if index < len(column) else None
                if _finite(value) is None:
                    continue
                x1 = _scale(low, high, left, width, float(value))
                if float(value) >= 0:
                    scene.rect(pos, y, x1 - pos, band, fill=colors[series_index])
                    if labeled[series_index]:
                        _paint_value(scene, x1 + size * 0.2, y, _at(supplied, series_index, index, value), size, anchor='start')
                    pos = x1
                else:
                    scene.rect(x1, y, neg - x1, band, fill=colors[series_index])
                    if labeled[series_index]:
                        _paint_value(scene, x1 - size * 0.2, y, _at(supplied, series_index, index, value), size, anchor='end')
                    neg = x1
        else:
            band = slot * 0.72 / groups
            for series_index, column in enumerate(columns):
                value = column[index] if index < len(column) else None
                if _finite(value) is None:
                    continue
                x1 = _scale(low, high, left, width, float(value))
                y = top + index * slot + slot * 0.14 + series_index * band
                x, w = (baseline, x1 - baseline) if float(value) >= 0 else (x1, baseline - x1)
                scene.rect(x, y, w, band * 0.9, fill=colors[series_index])
                if labeled[series_index]:
                    end = x + w if float(value) >= 0 else x
                    _paint_value(scene, end + size * 0.15, y, _at(supplied, series_index, index, value), size, anchor='start')


def _lines(scene, columns, cats, colors, series, left, top, width, height, low, high, size, *, area, chart_name, supplied, labeled):
    count = max(len(cats), 1)
    slot = width / count
    baseline = _scale(low, high, top + height, -height, 0.0)
    for series_index, column in enumerate(columns):
        points = []
        runs = []
        markers_at = []
        for index, value in enumerate(column):
            if _finite(value) is None:
                if len(points) >= 2:
                    runs.append(points)
                points = []
                continue
            x = left + (index + 0.5) * slot
            y = _scale(low, high, top + height, -height, float(value))
            points.append((x, y))
            markers_at.append((x, y))
            if labeled[series_index]:
                _paint_value(scene, x, y - size, _at(supplied, series_index, index, value), size)
        if len(points) >= 2:
            runs.append(points)
        color = colors[series_index]
        width_px = ((series[series_index].get('style') or {}).get('width') or 2) * max(1.0, size / 14)
        for run in runs:
            if area:
                polygon = list(run) + [(run[-1][0], baseline), (run[0][0], baseline)]
                scene.polygon(polygon, fill=color, stroke=None)
            scene.line(run, color, sw=width_px)
        markers = 'MARKERS' in chart_name or (series[series_index].get('style') or {}).get('markers')
        if markers:
            for x, y in markers_at:
                scene.circle(x, y, max(2.5, size * 0.22), fill=color)


def _axis_labels(scene, cats, left, top, width, height, size, *, horizontal):
    count = max(len(cats), 1)
    if horizontal:
        slot = height / count
        for index, label in enumerate(cats):
            scene.text(left - size * 0.3, top + index * slot + slot * 0.25, _clip(label, 18), size * 0.75, anchor='end')
        return
    slot = width / count
    for index, label in enumerate(cats):
        scene.text(left + (index + 0.5) * slot, top + height + size * 0.35, _clip(label, 16), size * 0.75, anchor='middle')


def _at(supplied, series_index, index, fallback):
    if series_index < len(supplied) and index < len(supplied[series_index]):
        return supplied[series_index][index]
    return fallback


def _clip(text, limit):
    text = str(text)
    if len(text) <= limit:
        return text
    return text[: limit - 1] + '…'


def _pie(scene, plan, *, title):
    size = _font(scene)
    if title and plan.get('title'):
        scene.text(size, size * 0.35, plan['title'], size * 1.15)
    series = (plan.get('series') or [{}])[0]
    values = list(series.get('values') or [])
    labels = [str(item) for item in plan.get('categories') or []]
    finite = [(label, value) for label, value in zip(labels, values) if _finite(value) is not None and float(value) > 0]
    total = sum(float(value) for _, value in finite) or 1.0
    cx, cy = scene.width * 0.42, scene.height * 0.52
    radius = min(scene.width, scene.height) * 0.32
    hole = plan.get('hole') or 0
    try:
        hole = float(hole)
    except (TypeError, ValueError):
        hole = 0
    inner = radius * (hole / 100.0 if hole > 1 else hole)
    cursor = 270.0
    colors = [_PALETTE[index % len(_PALETTE)] for index in range(len(finite))]
    for index, (label, value) in enumerate(finite):
        span = 360.0 * float(value) / total
        _wedge(scene, cx, cy, radius, inner, cursor, cursor + span, colors[index])
        mid = math.radians(cursor + span / 2)
        # Clockwise from the positive x-axis, matching the Office pie adjustment.
        lx = cx + (radius + size) * math.cos(mid)
        ly = cy + (radius + size) * math.sin(mid)
        scene.text(lx, ly, _clip(label, 18), size * 0.8, anchor='middle')
        cursor += span
    _legend(scene, [label for label, _ in finite], colors, scene.width * 0.72, size * 3, size)


def _wedge(scene, cx, cy, outer, inner, start, end, fill):
    span = (end - start) % 360 or 360
    steps = max(8, int(span / 6))
    outer_pts = [_arc(cx, cy, outer, start + span * index / steps) for index in range(steps + 1)]
    if inner > 0:
        inner_pts = [_arc(cx, cy, inner, start + span * index / steps) for index in range(steps, -1, -1)]
        scene.polygon(outer_pts + inner_pts, fill=fill, stroke=(255, 255, 255), sw=1)
    else:
        scene.polygon([(cx, cy)] + outer_pts, fill=fill, stroke=(255, 255, 255), sw=1)


def _arc(cx, cy, radius, degrees):
    theta = math.radians(degrees)
    return (cx + radius * math.cos(theta), cy + radius * math.sin(theta))


def _radar(scene, plan, *, title):
    size = _font(scene)
    if title and plan.get('title'):
        scene.text(size, size * 0.3, plan['title'], size * 1.1)
    cats = [str(item) for item in plan.get('categories') or []]
    series = plan.get('series') or []
    count = max(len(cats), 3)
    cx, cy = scene.width * 0.45, scene.height * 0.52
    radius = min(scene.width, scene.height) * 0.32
    flat = [value for entry in series for value in entry.get('values') or []]
    high = max([float(value) for value in flat if _finite(value) is not None] or [1.0])
    high = high or 1.0
    rings = []
    for step in range(count):
        rings.append(_polar(cx, cy, radius, step, count))
    scene.polygon(rings, fill=None, stroke=(203, 213, 225), sw=1)
    for step, label in enumerate(cats):
        point = _polar(cx, cy, radius * 1.08, step, count)
        scene.line([(cx, cy), _polar(cx, cy, radius, step, count)], (226, 232, 240), sw=1)
        scene.text(point[0], point[1], _clip(label, 14), size * 0.75, anchor='middle')
    for index, entry in enumerate(series):
        color = _series_color(entry.get('style'), index)
        points = []
        for step, value in enumerate(entry.get('values') or []):
            if _finite(value) is None:
                continue
            points.append(_polar(cx, cy, radius * float(value) / high, step, count))
        if len(points) >= 3:
            scene.polygon(points, fill=None, stroke=color, sw=1.8)
            if str(plan.get('chart')) == 'RADAR_FILLED':
                scene.polygon(points, fill=color, stroke=color, sw=1)
        for point in points:
            scene.circle(point[0], point[1], max(2.0, size * 0.16), fill=color)


def _polar(cx, cy, radius, step, count):
    theta = 2 * math.pi * step / count
    return (cx + radius * math.sin(theta), cy - radius * math.cos(theta))


def _xy(scene, plan, *, title):
    series = plan.get('series') or []
    names = [entry.get('name') or ('Series %d' % (index + 1)) for index, entry in enumerate(series)]
    colors = [_series_color(entry.get('style'), index) for index, entry in enumerate(series)]
    left, top, width, height, size = _margins(scene, plan, title=title, legend=len(series) > 1)
    if title and plan.get('title'):
        scene.text(left, size * 0.35, plan['title'], size * 1.15)
    if len(series) > 1:
        _legend(scene, names, colors, left + width + size * 0.5, top, size)
    xs, ys = [], []
    for entry in series:
        for point in entry.get('points') or []:
            if len(point) >= 2 and _finite(point[0]) is not None and _finite(point[1]) is not None:
                xs.append(float(point[0]))
                ys.append(float(point[1]))
    x0, x1 = _span(xs, zero=False)
    y0, y1 = _span(ys, zero=False)
    scene.rect(left, top, width, height, stroke=(226, 232, 240), sw=1)
    if plan.get('x_title'):
        scene.text(left + width / 2, top + height + size * 1.8, plan['x_title'], size * 0.8, anchor='middle')
    if plan.get('y_title'):
        scene.text(size * 0.3, top + height / 2, plan['y_title'], size * 0.8)
    chart = str(plan.get('chart') or '')
    lines = 'LINES' in chart or plan.get('mode') != 'bubble'
    markers = chart in ('XY_SCATTER', 'BUBBLE', 'XY_SCATTER_LINES') or chart == ''
    if chart == 'XY_SCATTER_LINES_NO_MARKERS':
        markers = False
        lines = True
    if chart == 'XY_SCATTER':
        lines = False
        markers = True
    sizes = [float(point[2]) for entry in series for point in entry.get('points') or [] if len(point) >= 3 and _finite(point[2]) is not None and float(point[2]) > 0]
    size_low = min(sizes) if sizes else 1
    size_high = max(sizes) if sizes else 1
    for index, entry in enumerate(series):
        color = colors[index]
        points = []
        for point in entry.get('points') or []:
            if len(point) < 2 or _finite(point[0]) is None or _finite(point[1]) is None:
                continue
            x = _scale(x0, x1, left, width, float(point[0]))
            y = _scale(y0, y1, top + height, -height, float(point[1]))
            points.append((x, y, point[2] if len(point) >= 3 else None))
        if lines and len(points) >= 2:
            scene.line([(item[0], item[1]) for item in points], color, sw=max(1.25, size / 10))
        if markers or plan.get('mode') == 'bubble':
            for x, y, magnitude in points:
                radius = max(2.4, size * 0.18)
                if plan.get('mode') == 'bubble' and _finite(magnitude) is not None and float(magnitude) > 0:
                    frac = 0.5 if size_high == size_low else (float(magnitude) - size_low) / (size_high - size_low)
                    radius = size * (0.18 + 0.55 * frac)
                scene.circle(x, y, radius, fill=color)
        if (entry.get('style') or {}).get('labels'):
            for point in entry.get('points') or []:
                if len(point) < 2 or _finite(point[0]) is None or _finite(point[1]) is None:
                    continue
                x = _scale(x0, x1, left, width, float(point[0]))
                y = _scale(y0, y1, top + height, -height, float(point[1]))
                _paint_value(scene, x, y - size, point[1], size)


def _draw_shapes(scene, plan, *, title):
    shape = plan.get('shape')
    if title and plan.get('title'):
        scene.text(16, 12, plan['title'], _font(scene))
    if shape == 'boxes':
        _boxes(scene, plan)
    elif shape == 'forest':
        _forest(scene, plan)
    elif shape in ('table', 'grid'):
        _heat(scene, plan)
    elif shape == 'funnel':
        _funnel(scene, plan)
    elif shape == 'rose':
        _rose(scene, plan)
    elif shape == 'polar-bars':
        _polar_bars(scene, plan)
    elif shape in ('polar-line', 'polar-scatter'):
        _polar_points(scene, plan, lines=shape == 'polar-line')
    elif shape == 'parallel':
        _parallel(scene, plan)
    elif shape == 'ternary':
        _ternary(scene, plan)
    elif shape == 'vectors':
        _vectors(scene, plan)
    elif shape == 'gauge':
        _gauge(scene, plan)
    else:
        _notice(scene, plan.get('family') or 'Chart', plan.get('representation') or shape or 'vector image')


def _boxes(scene, plan):
    groups = plan.get('groups') or []
    values = []
    for group in groups:
        for key in ('lower', 'q1', 'median', 'q3', 'upper'):
            if _finite(group.get(key)) is not None:
                values.append(float(group[key]))
        values.extend(float(item) for item in group.get('outliers') or [] if _finite(item) is not None)
    low, high = _span(values, zero=False)
    size = _font(scene)
    left, top, width, height = size * 4, size * 2, scene.width - size * 5, scene.height - size * 5
    count = max(len(groups), 1)
    slot = width / count
    fill = _rgb(plan.get('fill')) or _PALETTE[0]
    ink = _rgb(plan.get('ink')) or fill
    for index, group in enumerate(groups):
        cx = left + (index + 0.5) * slot
        if any(_finite(group.get(key)) is None for key in ('lower', 'q1', 'median', 'q3', 'upper')):
            continue
        y = lambda value: _scale(low, high, top + height, -height, float(value))
        scene.line([(cx, y(group['lower'])), (cx, y(group['upper']))], ink, sw=1.4)
        cap = slot * 0.12
        scene.line([(cx - cap, y(group['lower'])), (cx + cap, y(group['lower']))], ink, sw=1.4)
        scene.line([(cx - cap, y(group['upper'])), (cx + cap, y(group['upper']))], ink, sw=1.4)
        box_top = y(group['q3'])
        box_height = y(group['q1']) - box_top
        scene.rect(cx - slot * 0.22, box_top, slot * 0.44, box_height, fill=fill, stroke=ink, sw=1.2)
        scene.line([(cx - slot * 0.22, y(group['median'])), (cx + slot * 0.22, y(group['median']))], (255, 255, 255), sw=2)
        for outlier in group.get('outliers') or []:
            if _finite(outlier) is None:
                continue
            scene.circle(cx, y(outlier), max(2.5, size * 0.18), fill=ink)
        scene.text(cx, top + height + size * 0.4, _clip(_text_of(group.get('label')), 14), size * 0.75, anchor='middle')


def _forest(scene, plan):
    rows = plan.get('rows') or []
    values = []
    for row in rows:
        for key in ('estimate', 'lower', 'upper'):
            if _finite(row.get(key)) is not None:
                values.append(float(row[key]))
    if _finite(plan.get('reference')) is not None:
        values.append(float(plan['reference']))
    low, high = _span(values, zero=False)
    size = _font(scene)
    left, top = scene.width * 0.32, size * 2
    width, height = scene.width * 0.6, scene.height - size * 4
    count = max(len(rows), 1)
    slot = height / count
    ink = _rgb(plan.get('ink')) or _PALETTE[0]
    if _finite(plan.get('reference')) is not None:
        x = _scale(low, high, left, width, float(plan['reference']))
        scene.line([(x, top), (x, top + height)], (148, 163, 184), sw=1.2)
    for index, row in enumerate(rows):
        y = top + (index + 0.5) * slot
        scene.text(left - size * 0.4, y - size * 0.35, _clip(row.get('label') or '', 22), size * 0.8, anchor='end')
        if _finite(row.get('lower')) is not None and _finite(row.get('upper')) is not None:
            x0 = _scale(low, high, left, width, float(row['lower']))
            x1 = _scale(low, high, left, width, float(row['upper']))
            scene.line([(x0, y), (x1, y)], ink, sw=1.6)
        if _finite(row.get('estimate')) is not None:
            scene.circle(_scale(low, high, left, width, float(row['estimate'])), y, max(3.0, size * 0.22), fill=ink)


def _heat(scene, plan):
    columns = plan.get('columns') or []
    rows = plan.get('rows') or []
    size = _font(scene)
    left, top = size * 4.2, size * 2.4
    width, height = scene.width - left - size, scene.height - top - size
    cols = max(len(columns), 1)
    row_count = max(len(rows), 1)
    cell_w, cell_h = width / cols, height / row_count
    for index, label in enumerate(columns):
        scene.text(left + (index + 0.5) * cell_w, top - size * 1.1, _clip(label, 12), size * 0.7, anchor='middle')
    for row_index, row in enumerate(rows):
        scene.text(left - size * 0.3, top + row_index * cell_h + cell_h * 0.3, _clip(row.get('header') or '', 14), size * 0.7, anchor='end')
        for col_index, cell in enumerate(row.get('cells') or []):
            fill = _rgb(cell.get('fill')) or (238, 238, 238)
            scene.rect(left + col_index * cell_w, top + row_index * cell_h, cell_w - 1, cell_h - 1, fill=fill)
            if cell.get('value') is not None:
                scene.text(
                    left + (col_index + 0.5) * cell_w,
                    top + row_index * cell_h + cell_h * 0.3,
                    _value_text(cell.get('value')),
                    min(size * 0.65, cell_h * 0.4),
                    anchor='middle',
                )


def _positive(value):
    number = _finite(value)
    if number is None or number <= 0:
        return 0.0
    return number


def _node_label(node):
    return str(node.get('name') or node.get('id') or '')


def _chart_roots(chart):
    option = getattr(chart, '_option', None) or {}
    series = option.get('series') or []
    if isinstance(series, dict):
        series = [series]
    roots = []
    for item in series:
        if isinstance(item, dict) and isinstance(item.get('data'), list):
            roots.extend(node for node in item['data'] if isinstance(node, dict))
    return roots


def _draw_chartex_shapes(scene, chart, plan, *, title):
    """Rectangles, rings, or trapezoids. Not a table of the values."""
    if title and plan.get('title'):
        scene.text(16, 12, plan['title'], _font(scene))
    layout = plan.get('layout')
    if layout == 'funnel':
        _draw_supplied_funnel(scene, plan)
    elif layout == 'sunburst':
        _draw_supplied_sunburst(scene, _chart_roots(chart))
    else:
        _draw_supplied_treemap(scene, _chart_roots(chart))


def _draw_supplied_funnel(scene, plan):
    """Trapezoids from the supplied stage values, the geometry used at 14ccf324."""
    labels = [path[-1] if path else '' for path in plan.get('levels') or []]
    values = list(plan.get('chartex_values') or [])
    if not values:
        return
    numbers = [float(value) for value in values]
    low, high = min(numbers), max(numbers)

    def width(number):
        if high == low:
            return 0.76
        return 0.08 + (number - low) / (high - low) * (0.76 - 0.08)

    widths = [width(number) for number in numbers]
    bottoms = widths[1:] + [widths[-1]]
    size = _font(scene)
    top = size * 1.6
    height = (scene.height - top - size) / max(len(values), 1)
    cx = scene.width * 0.58
    span = scene.width * 0.5
    for index, (label, raw, top_w, bot_w) in enumerate(zip(labels, values, widths, bottoms)):
        y = top + index * height
        top_px = span * top_w
        bot_px = span * bot_w
        fill = _PALETTE[index % len(_PALETTE)]
        scene.polygon([
            (cx - top_px / 2, y + 2),
            (cx + top_px / 2, y + 2),
            (cx + bot_px / 2, y + height - 2),
            (cx - bot_px / 2, y + height - 2),
        ], fill=fill, stroke=(255, 255, 255), sw=1)
        scene.text(size, y + height * 0.28, _clip(label, 16), size * 0.85)
        scene.text(size, y + height * 0.62, _value_text(raw), size * 0.8)


def _draw_supplied_treemap(scene, roots):
    pad = 16
    _tile_treemap(scene, roots, pad, pad, scene.width - pad * 2, scene.height - pad * 2, 0)


def _tile_treemap(scene, nodes, x, y, w, h, depth):
    if not nodes or w < 4 or h < 4:
        return
    if len(nodes) == 1:
        _tile_one(scene, nodes[0], x, y, w, h, depth)
        return
    weights = [_positive(node.get('value')) or 1.0 for node in nodes]
    total = sum(weights) or 1.0
    cursor = 0.0
    vertical = w >= h
    span = w if vertical else h
    for node, weight in zip(nodes, weights):
        share = span * weight / total
        if vertical:
            _tile_one(scene, node, x + cursor, y, share, h, depth)
        else:
            _tile_one(scene, node, x, y + cursor, w, share, depth)
        cursor += share


def _tile_one(scene, node, x, y, w, h, depth):
    if w < 4 or h < 4:
        return
    fill = _PALETTE[depth % len(_PALETTE)]
    scene.rect(x, y, w, h, fill=fill, stroke=(255, 255, 255), sw=2)
    children = [child for child in (node.get('children') or []) if isinstance(child, dict)]
    label = _node_label(node)
    value = _value_text(node.get('value'))
    scene.text(x + 8, y + 6, _clip(label, 24), 14, fill=(255, 255, 255))
    scene.text(x + 8, y + 24, value, 13, fill=(255, 255, 255))
    if not children:
        return
    weights = [_positive(child.get('value')) for child in children]
    own = _positive(node.get('value'))
    remainder = own - sum(weights) if own > sum(weights) else 0.0
    header = min(44, h * 0.22)
    inner_y = y + header
    inner_h = h - header - 4
    inner_x = x + 4
    inner_w = w - 8
    if inner_w < 8 or inner_h < 8:
        return
    segments = []
    if remainder > 0:
        segments.append((None, remainder))
    segments.extend((child, weight) for child, weight in zip(children, weights) if weight > 0)
    total = sum(weight for _, weight in segments) or 1.0
    cursor = 0.0
    vertical = inner_w >= inner_h
    span = inner_w if vertical else inner_h
    for child, weight in segments:
        share = span * weight / total
        if vertical:
            box = (inner_x + cursor, inner_y, share, inner_h)
        else:
            box = (inner_x, inner_y + cursor, inner_w, share)
        cursor += share
        if child is None:
            scene.rect(*box, fill=_PALETTE[(depth + 1) % len(_PALETTE)], stroke=(255, 255, 255), sw=1)
        else:
            _tile_one(scene, child, *box, depth + 1)
    for child, weight in zip(children, weights):
        if weight <= 0:
            scene.text(x + 8, y + h - 18, _clip(_node_label(child), 18) + ' ' + _value_text(child.get('value')), 12, fill=(255, 255, 255))


def _draw_supplied_sunburst(scene, roots):
    if not roots:
        return
    cx = scene.width * 0.42
    cy = scene.height * 0.52
    radius = min(scene.width, scene.height) * 0.34
    if len(roots) == 1:
        _sun_node(scene, roots[0], cx, cy, 0, radius, -90, 270, 0, full=True)
        return
    _sun_ring(scene, roots, cx, cy, radius * 0.2, radius, -90, 360, 0)


def _sun_node(scene, node, cx, cy, inner, outer, start, end, depth, *, full=False):
    fill = _PALETTE[depth % len(_PALETTE)]
    _wedge(scene, cx, cy, outer * 0.45 if full else outer, inner, start, end, fill)
    scene.text(cx - 40, cy - 16, _clip(_node_label(node), 16), 14, fill=(255, 255, 255), anchor='start')
    scene.text(cx - 40, cy + 2, _value_text(node.get('value')), 13, fill=(255, 255, 255), anchor='start')
    children = [child for child in (node.get('children') or []) if isinstance(child, dict)]
    if not children:
        return
    weights = [_positive(child.get('value')) for child in children]
    own = _positive(node.get('value'))
    remainder = own - sum(weights) if own > sum(weights) else 0.0
    ring_inner = outer * 0.5
    ring_outer = outer
    _sun_ring(scene, children, cx, cy, ring_inner, ring_outer, -90, 360, depth + 1, remainder=remainder, owner=node)


def _sun_ring(scene, nodes, cx, cy, inner, outer, start, span, depth, remainder=0.0, owner=None):
    weights = [_positive(node.get('value')) for node in nodes]
    total = sum(weights) + remainder
    if total <= 0:
        total = float(len(nodes) or 1)
        weights = [1.0 for _ in nodes]
        remainder = 0.0
    cursor = start
    if remainder > 0 and owner is not None:
        sweep = span * remainder / total
        _wedge(scene, cx, cy, outer, inner, cursor, cursor + sweep, _PALETTE[depth % len(_PALETTE)])
        cursor += sweep
    for node, weight in zip(nodes, weights):
        if weight <= 0:
            scene.text(scene.width * 0.72, 24 + depth * 18, _clip(_node_label(node), 16) + ' ' + _value_text(node.get('value')), 12)
            continue
        sweep = span * weight / total
        _wedge(scene, cx, cy, outer, inner, cursor, cursor + sweep, _PALETTE[(depth + 1) % len(_PALETTE)])
        mid = math.radians(cursor + sweep / 2)
        scene.text(cx + (inner + outer) / 2 * math.cos(mid), cy + (inner + outer) / 2 * math.sin(mid), _clip(_node_label(node), 12), 11, fill=(255, 255, 255), anchor='middle')
        cursor += sweep


def _funnel(scene, plan):
    stages = plan.get('stages') or []
    size = _font(scene)
    top = size * 1.6
    height = (scene.height - top - size) / max(len(stages), 1)
    cx = scene.width * 0.58
    span = scene.width * 0.5
    for index, stage in enumerate(stages):
        y = top + index * height
        top_w = span * float(stage.get('top') or 0.5)
        bot_w = span * float(stage.get('bottom') or stage.get('top') or 0.5)
        fill = _rgb(stage.get('fill')) or _PALETTE[index % len(_PALETTE)]
        scene.polygon([
            (cx - top_w / 2, y + 2),
            (cx + top_w / 2, y + 2),
            (cx + bot_w / 2, y + height - 2),
            (cx - bot_w / 2, y + height - 2),
        ], fill=fill, stroke=(255, 255, 255), sw=1)
        scene.text(size, y + height * 0.3, _clip(stage.get('label') or '', 16), size * 0.8)


def _rose(scene, plan):
    wedges = plan.get('wedges') or []
    cx, cy = scene.width * 0.42, scene.height * 0.52
    radius = min(scene.width, scene.height) * 0.34
    for index, wedge in enumerate(wedges):
        outer = radius * float(wedge.get('outer') or 1)
        inner = radius * float(wedge.get('inner') or 0)
        fill = _rgb(wedge.get('fill')) or _PALETTE[index % len(_PALETTE)]
        _wedge(scene, cx, cy, outer, inner, float(wedge['start']), float(wedge['start']) + float(wedge['span']), fill)


def _polar_bars(scene, plan):
    cx, cy = scene.width / 2, scene.height / 2
    radius = min(scene.width, scene.height) * 0.38
    scene.circle(cx, cy, radius, stroke=(226, 232, 240), sw=1)
    for index, bar in enumerate(plan.get('bars') or []):
        fill = _rgb(bar.get('fill')) or _PALETTE[index % len(_PALETTE)]
        outer = radius * float(bar.get('radius') or 0)
        span = float(bar.get('span') or 12)
        start = float(bar.get('angle') or 0) - span / 2
        _wedge(scene, cx, cy, outer, 0, _top_clockwise(start), _top_clockwise(start + span), fill)


def _top_clockwise(angle):
    """Convert an angle measured clockwise from the top into the pie convention."""
    return 90 - angle


def _polar_points(scene, plan, *, lines):
    cx, cy = scene.width / 2, scene.height / 2
    radius = min(scene.width, scene.height) * 0.38
    scene.circle(cx, cy, radius, stroke=(226, 232, 240), sw=1)
    points = []
    ink = _rgb(plan.get('ink')) or _PALETTE[0]
    for item in plan.get('points') or []:
        theta = math.radians(float(item.get('angle') or 0))
        dist = radius * float(item.get('radius') or 0)
        points.append((cx + dist * math.sin(theta), cy - dist * math.cos(theta)))
    if lines and len(points) >= 2:
        scene.line(points + ([points[0]] if len(points) > 2 else []), ink, sw=1.6)
    for point in points:
        scene.circle(point[0], point[1], max(3.0, radius * 0.035), fill=ink)


def _parallel(scene, plan):
    axes = plan.get('axes') or []
    lines = plan.get('lines') or []
    size = _font(scene)
    left, right = size * 3, scene.width - size * 2
    top, bottom = size * 3, scene.height - size * 2
    count = max(len(axes) - 1, 1)
    palette = [_rgb(color) or _PALETTE[index % len(_PALETTE)] for index, color in enumerate(plan.get('palette') or _PALETTE)]
    for index, axis in enumerate(axes):
        x = left + (right - left) * index / count
        scene.line([(x, top), (x, bottom)], (148, 163, 184), sw=1.2)
        scene.text(x, top - size * 1.2, _clip(axis.get('name') or '', 12), size * 0.7, anchor='middle')
    for index, line in enumerate(lines):
        color = palette[index % len(palette)] if palette else _PALETTE[0]
        points = []
        for axis_index, position in line.get('points') or []:
            x = left + (right - left) * axis_index / count
            y = bottom - (bottom - top) * float(position)
            points.append((x, y))
        scene.line(points, color, sw=1.3)


def _ternary(scene, plan):
    size = _font(scene)
    left, top = scene.width * 0.2, size * 2
    side = min(scene.width, scene.height) * 0.62
    height = side * math.sqrt(3) / 2
    a = (left, top + height)
    b = (left + side, top + height)
    c = (left + side / 2, top)
    ink = _rgb(plan.get('fill')) or _PALETTE[0]
    scene.polygon([a, b, c], fill=None, stroke=ink, sw=1.4)
    xs = [point['x'] for point in plan.get('points') or []]
    ys = [point['y'] for point in plan.get('points') or []]
    if not xs:
        return
    x0, x1 = min(xs), max(xs)
    y0, y1 = min(ys), max(ys)
    if x0 == x1:
        x0, x1 = x0 - 1, x1 + 1
    if y0 == y1:
        y0, y1 = y0 - 1, y1 + 1
    for point in plan['points']:
        # The stored projection already uses x = b + c/2 and y = sqrt(3)*c/2.
        px = left + (float(point['x']) - x0) / (x1 - x0) * side
        py = top + height - (float(point['y']) - y0) / (y1 - y0) * height
        scene.circle(px, py, max(3.0, size * 0.2), fill=ink)


def _vectors(scene, plan):
    size = _font(scene)
    left, top = size * 3, size * 2
    width, height = scene.width - size * 4, scene.height - size * 4
    x0, x1 = _span([plan.get('xmin'), plan.get('xmax')], zero=False)
    y0, y1 = _span([plan.get('ymin'), plan.get('ymax')], zero=False)
    ink = _rgb(plan.get('ink')) or _PALETTE[0]
    scene.rect(left, top, width, height, stroke=(226, 232, 240), sw=1)
    for vector in plan.get('vectors') or []:
        if any(_finite(vector.get(key)) is None for key in ('x', 'y', 'xend', 'yend')):
            continue
        x = _scale(x0, x1, left, width, float(vector['x']))
        y = _scale(y0, y1, top + height, -height, float(vector['y']))
        xe = _scale(x0, x1, left, width, float(vector['xend']))
        ye = _scale(y0, y1, top + height, -height, float(vector['yend']))
        scene.line([(x, y), (xe, ye)], ink, sw=1.5)
        scene.circle(xe, ye, max(2.5, size * 0.16), fill=ink)


def _gauge(scene, plan):
    size = _font(scene)
    cx, cy = scene.width / 2, scene.height * 0.62
    radius = min(scene.width, scene.height) * 0.34
    low, high = float(plan.get('min')), float(plan.get('max'))
    value = float(plan.get('value'))
    fill = _rgb(plan.get('fill')) or _PALETTE[0]
    _wedge(scene, cx, cy, radius, radius * 0.72, 180, 360, (226, 232, 240))
    if high != low:
        frac = max(0.0, min(1.0, (value - low) / (high - low)))
    else:
        frac = 0.0
    _wedge(scene, cx, cy, radius, radius * 0.72, 180, 180 + 180 * frac, fill)
    theta = math.radians(180 - 180 * frac)
    scene.line([(cx, cy), (cx + radius * 0.78 * math.cos(theta), cy - radius * 0.78 * math.sin(theta))], fill, sw=2)
    scene.text(cx, cy + size * 0.2, _text_of(plan.get('value')), size * 1.2, anchor='middle')
    if plan.get('label'):
        scene.text(cx, cy + size * 1.6, str(plan['label']), size * 0.85, anchor='middle')


def _draw_table(scene, chart, frame, reason, *, title):
    size = _font(scene)
    scene.text(size, size * 0.4, _family_name(chart), size * 1.15)
    scene.text(size, size * 1.8, _clip(reason, 90), size * 0.75, fill=(71, 85, 105))
    if frame is None:
        return
    columns = list(frame.columns)[:8]
    rows = min(frame.height, max(1, int((scene.height - size * 4) / (size * 1.15))))
    left = size
    top = size * 3.2
    col_w = (scene.width - size * 2) / max(len(columns), 1)
    for index, name in enumerate(columns):
        scene.text(left + index * col_w, top, _clip(name, 14), size * 0.75)
    for row_index in range(rows):
        for col_index, name in enumerate(columns):
            value = frame[name][row_index]
            shown = _value_text(value) if isinstance(value, (int, float)) and not isinstance(value, bool) else _clip(_text_of(value), 18)
            scene.text(
                left + col_index * col_w,
                top + size * 1.2 + row_index * size * 1.1,
                shown,
                size * 0.7,
                fill=(30, 41, 59),
            )


def svg_bytes(scene, *, width_in, height_in):
    """Serialize a scene as SVG. Numeric values are embedded with Python repr."""
    parts = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<svg xmlns="http://www.w3.org/2000/svg" width="%.4fin" height="%.4fin" viewBox="0 0 %s %s">' % (
            width_in, height_in, _num(scene.width), _num(scene.height),
        ),
    ]
    for op in scene.ops:
        kind = op['op']
        if kind == 'rect':
            parts.append('<rect x="%s" y="%s" width="%s" height="%s" %s/>' % (
                _num(op['x']), _num(op['y']), _num(max(op['w'], 0)), _num(max(op['h'], 0)), _paint(op),
            ))
        elif kind == 'line':
            parts.append('<polyline fill="none" points="%s" stroke="%s" stroke-width="%s" stroke-linejoin="round" stroke-linecap="round"/>' % (
                _points(op['points']), _hex(op['stroke']), _num(op['sw']),
            ))
        elif kind == 'polygon':
            parts.append('<polygon points="%s" %s/>' % (_points(op['points']), _paint(op)))
        elif kind == 'circle':
            parts.append('<circle cx="%s" cy="%s" r="%s" %s/>' % (
                _num(op['x']), _num(op['y']), _num(op['r']), _paint(op),
            ))
        elif kind == 'text':
            anchor = {'start': 'start', 'middle': 'middle', 'end': 'end'}.get(op['anchor'], 'start')
            parts.append('<text x="%s" y="%s" font-family="Helvetica, Arial, sans-serif" font-size="%s" fill="%s" text-anchor="%s" dominant-baseline="hanging">%s</text>' % (
                _num(op['x']), _num(op['y']), _num(op['size']), _hex(op['fill']), anchor, _xml(op['text']),
            ))
    parts.append('<metadata><plotengine xmlns="https://github.com/AdrianAntico/PlotEngine/documents/1" contract="documents/1">')
    for value in scene.values:
        parts.append('<v>%s</v>' % _xml(_text_of(value) if not isinstance(value, float) else repr(value)))
    parts.append('</plotengine></metadata></svg>')
    return ''.join(parts).encode('utf-8')


def _paint(op):
    fill = 'none' if op.get('fill') is None else _hex(op['fill'])
    stroke = 'none' if op.get('stroke') is None else _hex(op['stroke'])
    return 'fill="%s" stroke="%s" stroke-width="%s"' % (fill, stroke, _num(op.get('sw') or 0))


def _points(points):
    return ' '.join('%s,%s' % (_num(x), _num(y)) for x, y in points)


def _hex(color):
    rgb = _rgb(color) or (30, 41, 59)
    return '#%02X%02X%02X' % rgb


def _num(value):
    return ('%.3f' % float(value)).rstrip('0').rstrip('.')


def _xml(value):
    return (
        str(value)
        .replace('&', '&amp;')
        .replace('<', '&lt;')
        .replace('>', '&gt;')
        .replace('"', '&quot;')
    )
