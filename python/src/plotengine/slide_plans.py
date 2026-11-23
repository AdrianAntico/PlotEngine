"""Plans for the slide families that 9.0 drew as pictures."""
from __future__ import annotations

import math

from .slide_capabilities import GRID_CELL_LIMIT, picture_reason, representation_for
from .slide_draw import _scale_color, heat_mode


def _series(option):
    series = option.get('series') or []
    if isinstance(series, dict):
        series = [series]
    return [item for item in series if isinstance(item, dict)]


def _frame(chart):
    recipe = getattr(chart, '_recipe', None) or {}
    datasets = getattr(chart, '_datasets', None) or {}
    frame = datasets.get(recipe.get('data') or 'data')
    if frame is None and len(datasets) == 1:
        frame = next(iter(datasets.values()))
    return frame


def _number(value):
    if value is None or isinstance(value, bool):
        return None
    if isinstance(value, (int, float)):
        if isinstance(value, float) and not math.isfinite(value):
            return None
        return float(value)
    return None


def _text(value):
    if value is None:
        return ''
    if isinstance(value, float):
        return repr(value)
    return str(value)


def _column(frame, name):
    if frame is None or not isinstance(name, str) or name not in frame.columns:
        return None
    return frame[name].to_list()


def _palette(option):
    colors = option.get('color') or []
    if isinstance(colors, str):
        colors = [colors]
    parsed = []
    for color in colors:
        rgb = _hex(color)
        if rgb:
            parsed.append(rgb)
    return parsed or [(36, 88, 166)]


def _hex(value):
    if not isinstance(value, str):
        return None
    text = value.strip()
    if text.startswith('rgba') or text.startswith('rgb'):
        digits = text[text.find('(') + 1:text.find(')')].split(',')
        try:
            return tuple(int(float(part)) for part in digits[:3])
        except ValueError:
            return None
    if text.startswith('#') and len(text) in (4, 7):
        body = text[1:]
        if len(body) == 3:
            body = ''.join(char * 2 for char in body)
        try:
            return tuple(int(body[index:index + 2], 16) for index in (0, 2, 4))
        except ValueError:
            return None
    return None


def _stops(option):
    visual = option.get('visualMap')
    if isinstance(visual, list):
        visual = next((item for item in visual if isinstance(item, dict)), {})
    if not isinstance(visual, dict):
        visual = {}
    inbound = visual.get('inRange') if isinstance(visual.get('inRange'), dict) else {}
    colors = inbound.get('color') or []
    if isinstance(colors, str):
        colors = [colors]
    stops = [rgb for rgb in (_hex(color) for color in colors) if rgb]
    if not stops:
        stops = _palette(option)[:2] or [(232, 236, 244), (36, 88, 166)]
        if len(stops) == 1:
            stops = [(232, 236, 244), stops[0]]
    return {
        'kind': 'piecewise' if visual.get('type') == 'piecewise' else 'continuous',
        'min': _number(visual.get('min')),
        'max': _number(visual.get('max')),
        'stops': stops,
        'categories': list(visual.get('categories') or []),
    }


def _base(chart, family, notes):
    option = chart._option
    title = option.get('title') if isinstance(option.get('title'), dict) else {}
    text = option.get('textStyle') if isinstance(option.get('textStyle'), dict) else {}
    dropped = ['tooltip', 'brush selection', 'animation', 'data zoom', 'toolbox']
    for note in notes:
        if note not in dropped:
            dropped.append(note)
    return {
        'family': family,
        'notes': notes,
        'not_represented': dropped,
        'title': title.get('text') if isinstance(title.get('text'), str) and title.get('text') else None,
        'caption': title.get('subtext') if isinstance(title.get('subtext'), str) and title.get('subtext') else None,
        'legend': None,
        'font_family': text.get('fontFamily') if isinstance(text.get('fontFamily'), str) else None,
        'font_size': text.get('fontSize') if isinstance(text.get('fontSize'), (int, float)) and not isinstance(text.get('fontSize'), bool) else None,
        'missing': 0,
        'series': [],
        'cache': None,
        'editability_class': 'editable-shapes',
        'representation': representation_for(family),
    }


def _values(items):
    cache = []
    missing = 0
    for item in items:
        number = _number(item)
        if number is None:
            if item is None:
                missing += 1
            continue
        cache.append(number if isinstance(item, float) else float(item) if not isinstance(item, float) else item)
        if isinstance(item, float):
            cache[-1] = item
    return cache, missing


def plan_upgraded(chart, family):
    option = getattr(chart, '_option', None) or {}
    series = _series(option)
    recipe = getattr(chart, '_recipe', None) or {}
    args = recipe.get('args') or {}
    types = {item.get('type') for item in series}
    if family == 'Candles' or types == {'candlestick'}:
        return _candles(chart, 'Candles')
    if 'candlestick' in types:
        return 'fallback', 'candlestick series mixed with other series have no single stock chart'
    if family == 'Boxes' or types == {'boxplot'} or (types <= {'boxplot', 'scatter'} and 'boxplot' in types):
        return _boxes(chart, 'Boxes')
    if family == 'Forest' or any(item.get('id') == 'vi:interval' for item in series):
        return _forest(chart)
    if family == 'EffectScatter' or types == {'effectScatter'}:
        return _effect(chart)
    if family == 'Heatmap':
        return _matrix(chart, 'Heatmap', ('XVar', 'x'), ('YVar', 'y'), ('ZVar', 'value'))
    if family == 'MatrixHeatmap':
        return _pairs(chart, 'MatrixHeatmap')
    if family == 'Calendar':
        return _calendar(chart)
    if family == 'Funnel' or types == {'funnel'}:
        return _chartex_categories(chart, 'Funnel', 'funnel')
    if family == 'Treemap' or types == {'treemap'}:
        return _chartex_hierarchy(chart, 'Treemap', 'treemap')
    if family == 'Sunburst' or types == {'sunburst'}:
        return _chartex_hierarchy(chart, 'Sunburst', 'sunburst')
    if family == 'Pie' and (args.get('rose') not in (None, False) or any(item.get('roseType') for item in series)):
        return _rose(chart)
    if family == 'PolarBars':
        return _polar(chart, 'PolarBars', 'polar-bars')
    if family == 'PolarLines':
        return _polar(chart, 'PolarLines', 'polar-line')
    if family == 'PolarScatter':
        return _polar(chart, 'PolarScatter', 'polar-scatter')
    if family == 'Parallel':
        return _parallel(chart)
    if family == 'Ternary':
        return _ternary(chart)
    if family == 'Vectors':
        return _vectors(chart)
    if family == 'Gauge' or types == {'gauge'}:
        return _gauge(chart)
    known = picture_reason(family)
    if known and family not in ('Distribution', 'Diagnostics', 'Pie', 'PlotOption', 'Display'):
        return 'fallback', known[0]
    return None


def _boxes(chart, family):
    recipe = chart._recipe or {}
    mapping = recipe.get('mapping') or {}
    frame = _frame(chart)
    names = [mapping.get(key) for key in ('LabelVar', 'Lower', 'Q1', 'Median', 'Q3', 'Upper')]
    if frame is None or not all(isinstance(name, str) and name in frame.columns for name in names):
        return 'fallback', 'box plots are missing the retained five-number columns'
    groups = []
    cache = []
    columns = [frame[name].to_list() for name in names]
    for row in zip(*columns):
        label, lower, q1, median, q3, upper = row
        for value in (lower, q1, median, q3, upper):
            if isinstance(value, float):
                cache.append(value)
            elif _number(value) is not None:
                cache.append(float(value))
        groups.append({'label': label, 'lower': lower, 'q1': q1, 'median': median, 'q3': q3, 'upper': upper, 'outliers': []})
    series = _series(chart._option)
    if len(series) > 1:
        for item in series[1].get('data') or []:
            pair = item.get('value') if isinstance(item, dict) else item
            if isinstance(pair, (list, tuple)) and len(pair) >= 2 and isinstance(pair[0], int) and 0 <= pair[0] < len(groups):
                groups[pair[0]]['outliers'].append(pair[1])
                if isinstance(pair[1], float):
                    cache.append(pair[1])
                elif _number(pair[1]) is not None:
                    cache.append(float(pair[1]))
    style = series[0].get('itemStyle') if series and isinstance(series[0].get('itemStyle'), dict) else {}
    fill = _hex(style.get('color')) or _palette(chart._option)[0]
    ink = _hex(style.get('borderColor')) or fill
    plan = _base(chart, family, [
        'Office boxWhisker recomputes quartiles from raw observations',
        'the supplied five-number summary stays on the shapes',
    ])
    plan.update(mode='shapes', shape='boxes', groups=groups, fill=fill, ink=ink, cache=cache, missing=0)
    return 'native', plan


def _candles(chart, family):
    option = chart._option
    recipe = chart._recipe or {}
    mapping = recipe.get('mapping') or {}
    frame = _frame(chart)
    names = [mapping.get(key) for key in ('XVar', 'Open', 'Close', 'Low', 'High')]
    if not all(isinstance(name, str) for name in names):
        names = [mapping.get(key) for key in ('x', 'open', 'close', 'low', 'high')]
    if frame is None or not all(isinstance(name, str) and name in getattr(frame, 'columns', []) for name in names):
        return 'fallback', 'candles are missing retained open, high, low, or close columns'
    labels = [_text(value) for value in frame[names[0]].to_list()]
    opens, closes, lows, highs = (frame[name].to_list() for name in names[1:])
    columns = {'Open': [], 'High': [], 'Low': [], 'Close': []}
    missing = 0
    for op, cl, lo, hi in zip(opens, closes, lows, highs):
        numbers = (_number(op), _number(hi), _number(lo), _number(cl))
        if any(value is None for value in numbers):
            missing += 1
            for column in columns.values():
                column.append(None)
            continue
        columns['Open'].append(numbers[0])
        columns['High'].append(numbers[1])
        columns['Low'].append(numbers[2])
        columns['Close'].append(numbers[3])
    notes = ['JavaScript tooltip']
    plan = _base(chart, family, notes)
    style = {'color': None, 'width': None, 'markers': False, 'marker_size': None, 'smooth': False, 'labels': False, 'area': False}
    plan.update(
        mode='category', chart='LINE_MARKERS', pptx_type='STOCK', categories=labels, missing=missing,
        series=[{'name': name, 'values': columns[name], 'style': dict(style)} for name in ('Open', 'High', 'Low', 'Close')],
        stock=True, editability_class='native-chart',
    )
    item = (_series(option) or [{}])[0].get('itemStyle') if _series(option) else {}
    item = item if isinstance(item, dict) else {}
    plan['rise'] = _hex(item.get('color')) or (18, 140, 131)
    plan['fall'] = _hex(item.get('color0')) or (229, 139, 66)
    plan['not_represented'] = list(plan['not_represented']) + ['volume', 'JavaScript tooltip']
    return 'native', plan


def _forest(chart):
    recipe = chart._recipe or {}
    mapping = recipe.get('mapping') or {}
    frame = _frame(chart)
    names = {key: mapping.get(key) for key in ('label', 'estimate', 'lower', 'upper')}
    if frame is None or not all(isinstance(names[key], str) and names[key] in frame.columns for key in names):
        return 'fallback', 'forest is missing retained label, estimate, lower, or upper columns'
    rows = []
    cache = []
    missing = 0
    for label, estimate, lower, upper in zip(*(frame[names[key]].to_list() for key in ('label', 'estimate', 'lower', 'upper'))):
        if _number(estimate) is None:
            missing += 1
            continue
        if _number(lower) is None or _number(upper) is None:
            missing += 1
        for value in (estimate, lower, upper):
            if isinstance(value, float):
                cache.append(value)
            elif _number(value) is not None:
                cache.append(float(value))
        rows.append({'label': _text(label), 'estimate': estimate, 'lower': lower, 'upper': upper})
    if not rows:
        return 'fallback', 'forest has no finite supplied estimates'
    reference = (recipe.get('args') or {}).get('reference')
    plan = _base(chart, 'Forest', [
        'custom error bars did not survive a LibreOffice save, so the interval is a line between the supplied endpoints',
        'editing a shape does not recompute the interval',
    ])
    plan.update(
        mode='shapes', shape='forest', rows=rows, reference=reference, cache=cache, missing=missing,
        fill=_palette(chart._option)[0], ink=_palette(chart._option)[0],
    )
    return 'native', plan


def _effect(chart):
    series = _series(chart._option)
    if not series:
        return 'fallback', 'effect scatter has no series'
    points = []
    missing = 0
    for item in series[0].get('data') or []:
        pair = item.get('value') if isinstance(item, dict) else item
        if not isinstance(pair, (list, tuple)) or len(pair) < 2:
            missing += 1
            continue
        x_value, y_value = _number(pair[0]), _number(pair[1])
        if x_value is None or y_value is None:
            missing += 1
            continue
        points.append((pair[0] if isinstance(pair[0], float) else x_value, pair[1] if isinstance(pair[1], float) else y_value))
    if not points:
        return 'fallback', 'effect scatter has no finite supplied points'
    plan = _base(chart, 'EffectScatter', ['ripple animation'])
    style = {'color': _palette(chart._option)[0], 'width': None, 'markers': True, 'marker_size': 8, 'smooth': False, 'labels': False, 'area': False}
    cache, workbook = [], []
    cache.extend(point[0] for point in points)
    cache.extend(point[1] for point in points)
    for point in points:
        workbook.extend(point)
    plan.update(
        mode='xy', chart='XY_SCATTER', series=[{'name': 'points', 'points': points, 'style': style}],
        missing=missing, cache=cache, workbook=workbook, editability_class='native-chart',
    )
    plan['not_represented'] = list(plan['not_represented']) + ['ripple animation']
    return 'native', plan


def _grid(chart, family, x_name, y_name, value_name):
    frame = _frame(chart)
    if frame is None or not all(name in frame.columns for name in (x_name, y_name, value_name)):
        return None
    xs, ys, values = [], [], {}
    missing = 0
    for x_value, y_value, raw in zip(frame[x_name].to_list(), frame[y_name].to_list(), frame[value_name].to_list()):
        if x_value not in xs:
            xs.append(x_value)
        if y_value not in ys:
            ys.append(y_value)
        key = (x_value, y_value)
        if key in values and values[key] != raw:
            return 'conflict'
        values[key] = raw
        if raw is None:
            missing += 1
    return xs, ys, values, missing


def _matrix(chart, family, x_keys, y_keys, value_keys):
    mapping = (chart._recipe or {}).get('mapping') or {}
    x_name = next((mapping.get(key) for key in x_keys if isinstance(mapping.get(key), str)), None)
    y_name = next((mapping.get(key) for key in y_keys if isinstance(mapping.get(key), str)), None)
    value_name = next((mapping.get(key) for key in value_keys if isinstance(mapping.get(key), str)), None)
    built = _grid(chart, family, x_name, y_name, value_name)
    if built == 'conflict':
        return 'fallback', 'duplicate heatmap cells are not combined'
    if not built:
        return 'fallback', family + ' is missing retained row, column, or value columns'
    return _heat_plan(chart, family, built[0], built[1], built[2], built[3])


def _pairs(chart, family):
    series = _series(chart._option)
    data = series[0].get('data') if series else None
    if not isinstance(data, list):
        return 'fallback', family + ' is missing retained cells'
    xs, ys, values = [], [], {}
    missing = 0
    for item in data:
        row = item.get('value') if isinstance(item, dict) else item
        if not isinstance(row, (list, tuple)) or len(row) < 3:
            continue
        if row[0] not in xs:
            xs.append(row[0])
        if row[1] not in ys:
            ys.append(row[1])
        key = (row[0], row[1])
        if key in values and values[key] != row[2]:
            return 'fallback', 'duplicate heatmap cells are not combined'
        values[key] = row[2]
        if row[2] is None:
            missing += 1
    return _heat_plan(chart, family, xs, ys, values, missing)


def _heat_plan(chart, family, columns, row_names, values, missing):
    cells = len(columns) * len(row_names)
    if cells > GRID_CELL_LIMIT:
        return 'fallback', family + ' has %d cells; above %d cells the slide is a picture' % (cells, GRID_CELL_LIMIT)
    scale = _stops(chart._option)
    finite = [item for item in values.values() if _number(item) is not None]
    if scale['min'] is None:
        scale['min'] = min(finite) if finite else 0
    if scale['max'] is None:
        scale['max'] = max(finite) if finite else 1
    mode = heat_mode(len(row_names), len(columns))
    rows = []
    cache = []
    for row_name in row_names:
        cells_row = []
        for column in columns:
            raw = values.get((column, row_name))
            number = _number(raw)
            if isinstance(raw, float):
                cache.append(raw)
            elif number is not None:
                cache.append(number)
            cells_row.append({'value': raw if raw is None or isinstance(raw, (int, float)) else number, 'fill': _scale_color(number if number is not None else raw, scale)})
        rows.append({'header': _text(row_name), 'cells': cells_row})
    plan = _base(chart, family, ['colour legend is a sample of the scale, not a live visual map'])
    legend = []
    for step in (0, 0.5, 1):
        if scale['min'] is None or scale['max'] is None:
            continue
        value = scale['min'] + (scale['max'] - scale['min']) * step
        legend.append({'text': repr(value) if isinstance(value, float) else str(value), 'fill': _scale_color(value, scale)})
    plan.update(
        mode='shapes', shape='grid' if mode == 'grid' else 'table', columns=[_text(column) for column in columns],
        rows=rows, legend=legend, missing=missing, cache=cache,
        representation='rectangle grid, cell fill = colour scale' if mode == 'grid' else 'native table, cell fill = colour scale',
        descr='native table, cell fill = colour scale' if mode == 'table' else 'rectangle grid, cell fill = colour scale',
    )
    return 'native', plan


def _calendar(chart):
    from datetime import date, timedelta
    recipe = chart._recipe or {}
    mapping = recipe.get('mapping') or {}
    frame = _frame(chart)
    day_name, value_name = mapping.get('date'), mapping.get('value')
    if frame is None or not all(isinstance(name, str) and name in frame.columns for name in (day_name, value_name)):
        return 'fallback', 'calendar is missing retained date or value columns'
    limits = (recipe.get('args') or {}).get('date_range') or []
    if not isinstance(limits, (list, tuple)) or len(limits) != 2:
        return 'fallback', 'calendar is missing its retained date range'
    present = {}
    missing = 0
    for day, raw in zip(frame[day_name].to_list(), frame[value_name].to_list()):
        present[str(day)[:10]] = raw
        if raw is None:
            missing += 1
    start, end = date.fromisoformat(str(limits[0])[:10]), date.fromisoformat(str(limits[1])[:10])
    monday = start - timedelta(days=start.weekday())
    weeks = []
    cursor = monday
    while cursor <= end:
        weeks.append(cursor)
        cursor += timedelta(days=7)
    columns = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
    if len(weeks) * 7 > GRID_CELL_LIMIT:
        return 'fallback', 'calendar has more than %d cells; the slide is a picture' % GRID_CELL_LIMIT
    scale = _stops(chart._option)
    finite = [_number(value) for value in present.values() if _number(value) is not None]
    if scale['min'] is None:
        scale['min'] = min(finite) if finite else 0
    if scale['max'] is None:
        scale['max'] = max(finite) if finite else 1
    rows = []
    cache = []
    for week in weeks:
        cells = []
        for offset in range(7):
            day = week + timedelta(days=offset)
            key = day.isoformat()
            if day < start or day > end or key not in present:
                cells.append({'value': None, 'fill': (238, 238, 238)})
                continue
            raw = present[key]
            number = _number(raw)
            if isinstance(raw, float):
                cache.append(raw)
            elif number is not None:
                cache.append(number)
            cells.append({'value': raw if isinstance(raw, (int, float)) or raw is None else number, 'fill': _scale_color(number, scale)})
        rows.append({'header': week.isoformat(), 'cells': cells})
    mode = heat_mode(len(rows), 7)
    plan = _base(chart, 'Calendar', ['weekday columns are Monday through Sunday', 'days outside the data stay empty'])
    plan.update(
        mode='shapes', shape='grid' if mode == 'grid' else 'table', columns=columns, rows=rows, missing=missing, cache=cache,
        legend=[{'text': repr(scale['min']), 'fill': _scale_color(scale['min'], scale)}, {'text': repr(scale['max']), 'fill': _scale_color(scale['max'], scale)}],
        representation='rectangle grid of days' if mode == 'grid' else 'native table of weeks by weekday, cell fill = colour scale',
    )
    return 'native', plan


def _rose(chart):
    recipe = chart._recipe or {}
    mapping = recipe.get('mapping') or {}
    frame = _frame(chart)
    label_name = mapping.get('LabelVar') or mapping.get('label')
    value_name = mapping.get('ValueVar') or mapping.get('value')
    if frame is None or not all(isinstance(name, str) and name in frame.columns for name in (label_name, value_name)):
        return 'fallback', 'rose pie is missing retained label or value columns'
    labels = frame[label_name].to_list()
    raw_values = frame[value_name].to_list()
    values = []
    for raw in raw_values:
        number = _number(raw)
        if number is None or number < 0:
            return 'fallback', 'rose wedges require nonnegative supplied values'
        values.append(raw if isinstance(raw, float) else number)
    total = sum(float(value) for value in values)
    if total <= 0:
        return 'fallback', 'rose wedges require a positive total'
    rose_type = (recipe.get('args') or {}).get('rose') or 'radius'
    if rose_type not in ('radius', 'area'):
        rose_type = 'radius'
    hole = (recipe.get('args') or {}).get('hole') or 0
    try:
        hole = float(hole)
    except (TypeError, ValueError):
        hole = 0
    outer_base = 1.0
    inner_base = (hole / 72.0) if hole else 0.0
    finite = [float(value) for value in values]
    low, high = min(finite), max(finite)
    colors = _palette(chart._option)
    wedges = []
    cursor = 270.0
    for index, (label, raw) in enumerate(zip(labels, values)):
        number = float(raw)
        span = 360.0 * number / total
        if rose_type == 'area':
            if math.sqrt(high) == math.sqrt(low):
                outer = outer_base
            else:
                outer = inner_base + (outer_base - inner_base) * (math.sqrt(number) - math.sqrt(low)) / (math.sqrt(high) - math.sqrt(low))
        else:
            outer = outer_base if high == low else inner_base + (outer_base - inner_base) * (number - low) / (high - low)
        wedges.append({
            'label': _text(label), 'value': raw, 'start': cursor % 360, 'end': (cursor + span) % 360,
            'span': span, 'outer': max(outer, 0.02), 'inner': inner_base if inner_base < outer else 0,
            'fill': colors[index % len(colors)],
        })
        cursor += span
    plan = _base(chart, 'Pie', ['rose wedges do not recompute when a shape is edited'])
    plan.update(mode='shapes', shape='rose', wedges=wedges, rose_type=rose_type, cache=[value if isinstance(value, float) else float(value) for value in values], missing=0,
                representation='preset PIE autoshapes' if inner_base == 0 else 'BLOCK_ARC autoshapes', kind_name='rose')
    plan['family'] = 'Pie'
    return 'native', plan


def _chartex_plan(chart, family, layout, levels, values, notes):
    cache = []
    kept_levels = []
    kept_values = []
    for path, raw in zip(levels, values):
        number = _number(raw)
        if number is None:
            continue
        kept_levels.append([_text(part) for part in path])
        kept_values.append(raw if isinstance(raw, float) else number)
        cache.append(raw if isinstance(raw, float) else number)
    if not kept_values:
        return 'fallback', family.lower() + ' has no finite supplied values'
    depth = max(len(path) for path in kept_levels)
    padded = [path + [path[-1]] * (depth - len(path)) for path in kept_levels]
    plan = _base(chart, family, notes)
    plan.update(
        mode='chartex', layout=layout, levels=padded, chartex_values=kept_values, cache=cache, missing=0,
        series_name=family, series=[{'name': family, 'values': kept_values}],
        editability_class='native-chart', representation=representation_for(family),
        pptx_type='chartEx', chart='chartEx',
    )
    return 'native', plan


def _chartex_hierarchy(chart, family, layout):
    nodes = []
    for item in _series(chart._option):
        data = item.get('data')
        if isinstance(data, list):
            nodes.extend(node for node in data if isinstance(node, dict))
    points = []

    def walk(node, ancestors):
        name = _text(node.get('name') or node.get('id') or '')
        path = ancestors + [name or 'node']
        if _number(node.get('value')) is not None:
            points.append((path, node.get('value')))
        for child in node.get('children') or []:
            if isinstance(child, dict):
                walk(child, path)

    for node in nodes:
        walk(node, [])
    if not points:
        return 'fallback', family.lower() + ' is missing hierarchy values'
    return _chartex_plan(
        chart, family, layout, [path for path, _ in points], [value for _, value in points],
        ['Office sizes a parent from the points under it; each supplied node value is still a point'],
    )


def _chartex_categories(chart, family, layout):
    recipe = chart._recipe or {}
    mapping = recipe.get('mapping') or {}
    frame = _frame(chart)
    label_name = mapping.get('LabelVar') or mapping.get('label')
    value_name = mapping.get('ValueVar') or mapping.get('value')
    series = _series(chart._option)
    rows = []
    if frame is not None and isinstance(label_name, str) and isinstance(value_name, str) and label_name in frame.columns and value_name in frame.columns:
        rows = list(zip(frame[label_name].to_list(), frame[value_name].to_list()))
    elif series and isinstance(series[0].get('data'), list):
        for item in series[0]['data']:
            if isinstance(item, dict):
                rows.append((item.get('name'), item.get('value')))
    if not rows:
        return 'fallback', family.lower() + ' is missing retained names or values'
    sort = (recipe.get('args') or {}).get('sort') or (series[0].get('sort') if series else None) or 'none'
    if sort == 'descending':
        rows = sorted(rows, key=lambda item: float(item[1]), reverse=True)
    elif sort == 'ascending':
        rows = sorted(rows, key=lambda item: float(item[1]))
    levels, values = [], []
    for label, raw in rows:
        if _number(raw) is None or _number(raw) < 0:
            return 'fallback', family.lower() + ' stages require nonnegative supplied values'
        levels.append([_text(label)])
        values.append(raw)
    return _chartex_plan(chart, family, layout, levels, values, ['no conversion rate is computed'])


def _polar_pairs(chart):
    series = _series(chart._option)
    if not series:
        return None
    pairs = []
    for item in series[0].get('data') or []:
        row = item.get('value') if isinstance(item, dict) else item
        if isinstance(row, (list, tuple)) and len(row) >= 2:
            radius, angle = _number(row[0]), _number(row[1])
            if radius is None or angle is None:
                continue
            pairs.append((row[0] if isinstance(row[0], float) else radius, row[1] if isinstance(row[1], float) else angle))
    return pairs


def _polar(chart, family, shape):
    pairs = _polar_pairs(chart)
    if not pairs:
        return 'fallback', family + ' is missing retained angle and radius values'
    if any(float(radius) < 0 for radius, _ in pairs):
        return 'fallback', 'a negative radius has no block-arc or polar position'
    radii = [float(radius) for radius, _ in pairs]
    high = max(radii) or 1.0
    angles = [float(angle) % 360 for _, angle in pairs]
    ordered = sorted(set(angles))
    if len(ordered) <= 1:
        span = 12.0
    else:
        gaps = [((b - a) % 360) or 360 for a, b in zip(ordered, ordered[1:] + ordered[:1])]
        span = min(gaps) * 0.8
    colors = _palette(chart._option)
    notes = ['angular width is 80% of the minimum gap between supplied angles, or 12 degrees when one angle is supplied', 'marker diameter is the series symbol size']
    plan = _base(chart, family, notes)
    if shape == 'polar-bars':
        bars = []
        for index, (radius, angle) in enumerate(pairs):
            bars.append({
                'angle': float(angle) % 360, 'angle_value': angle, 'radius': float(radius) / high, 'radius_value': radius,
                'span': span, 'fill': colors[index % len(colors)],
            })
        labels = [{'angle': step, 'text': str(step)} for step in (0, 90, 180, 270)]
        plan.update(mode='shapes', shape='polar-bars', bars=bars, angle_labels=labels, cache=[value for pair in pairs for value in pair], missing=0)
    else:
        points = [{'angle': float(angle) % 360, 'angle_value': angle, 'radius': float(radius) / high, 'radius_value': radius} for radius, angle in pairs]
        plan.update(mode='shapes', shape=shape, points=points, fill=colors[0], ink=colors[0], cache=[value for pair in pairs for value in pair], missing=0, marker=114300)
    return 'native', plan


def _parallel(chart):
    recipe = chart._recipe or {}
    mapping = recipe.get('mapping') or {}
    variables = mapping.get('variables')
    frame = _frame(chart)
    if frame is None or not isinstance(variables, (list, tuple)):
        return 'fallback', 'parallel coordinates are missing retained variable columns'
    axes = []
    columns = []
    for name in variables:
        if name not in frame.columns:
            return 'fallback', 'parallel coordinates are missing a retained variable column'
        raw = frame[name].to_list()
        numbers = [_number(value) for value in raw]
        if all(value is not None for value in numbers):
            low, high = min(numbers), max(numbers)
            span = high - low or 1
            positions = [(value - low) / span for value in numbers]
            ticks = [{'position': 0, 'text': repr(low) if isinstance(low, float) else str(low)}, {'position': 1, 'text': repr(high) if isinstance(high, float) else str(high)}]
        else:
            categories = list(dict.fromkeys(raw))
            index = {value: position for position, value in enumerate(categories)}
            last = max(len(categories) - 1, 1)
            positions = [index[value] / last for value in raw]
            ticks = [{'position': index[value] / last, 'text': _text(value)} for value in categories[:6]]
        axes.append({'name': name, 'ticks': ticks})
        columns.append(positions)
    lines = []
    cache = []
    for row_index in range(frame.height):
        points = []
        described = []
        for axis_index, name in enumerate(variables):
            raw = frame[name][row_index]
            points.append((axis_index, columns[axis_index][row_index]))
            described.append('%s=%s' % (name, _text(raw)))
            number = _number(raw)
            if isinstance(raw, float):
                cache.append(raw)
            elif number is not None:
                cache.append(number)
        lines.append({'points': points, 'descr': '; '.join(described)})
    plan = _base(chart, 'Parallel', ['categorical axes use evenly spaced positions', 'each variable keeps its own scale'])
    plan.update(mode='shapes', shape='parallel', axes=axes, lines=lines, palette=_palette(chart._option), cache=cache, missing=0)
    return 'native', plan


def _ternary(chart):
    series = _series(chart._option)
    points = []
    source = next((item for item in series if item.get('id') == 'supplied-compositions'), None)
    if source is None:
        return 'fallback', 'ternary compositions are missing retained components'
    for item in source.get('data') or []:
        row = item.get('value') if isinstance(item, dict) else item
        name = item.get('name') if isinstance(item, dict) else None
        if not isinstance(row, (list, tuple)) or len(row) < 5:
            continue
        points.append({'x': float(row[0]), 'y': float(row[1]), 'a': row[2], 'b': row[3], 'c': row[4], 'name': name})
    if not points:
        return 'fallback', 'ternary compositions are missing retained components'
    labels = ((chart._recipe or {}).get('args') or {}).get('labels')
    plan = _base(chart, 'Ternary', ['display coordinates are the engine projection, not a second copy of the components'])
    plan.update(
        mode='shapes', shape='ternary', points=points, labels=list(labels) if isinstance(labels, (list, tuple)) else None,
        fill=_palette(chart._option)[0], cache=[value for point in points for value in (point['a'], point['b'], point['c']) if _number(value) is not None],
        missing=0,
    )
    return 'native', plan


def _vectors(chart):
    series = _series(chart._option)
    source = next((item for item in series if item.get('id') == 'supplied-vectors'), series[0] if series else None)
    if source is None:
        return 'fallback', 'vectors are missing retained endpoints'
    vectors = []
    xs, ys = [], []
    for item in source.get('data') or []:
        coords = item.get('coords') if isinstance(item, dict) else None
        if not isinstance(coords, (list, tuple)) or len(coords) < 2:
            continue
        start, end = coords[0], coords[1]
        if len(start) < 2 or len(end) < 2:
            continue
        values = [_number(start[0]), _number(start[1]), _number(end[0]), _number(end[1])]
        if any(value is None for value in values):
            continue
        vectors.append({'x': start[0], 'y': start[1], 'xend': end[0], 'yend': end[1], 'name': item.get('name') if isinstance(item, dict) else None})
        xs.extend((values[0], values[2]))
        ys.extend((values[1], values[3]))
    if not vectors:
        return 'fallback', 'vectors are missing retained endpoints'
    plan = _base(chart, 'Vectors', ['JavaScript axis formatters are not evaluated; labels use the supplied values'])
    plan.update(
        mode='shapes', shape='vectors', vectors=vectors, xmin=min(xs), xmax=max(xs), ymin=min(ys), ymax=max(ys),
        ink=_palette(chart._option)[0], cache=[value for vector in vectors for value in (vector['x'], vector['y'], vector['xend'], vector['yend'])],
        missing=0,
    )
    return 'native', plan


def _gauge(chart):
    if getattr(chart, 'charts', None):
        return None
    recipe = chart._recipe or {}
    args = recipe.get('args') or {}
    series = _series(chart._option)
    if not series or series[0].get('type') != 'gauge':
        return None
    data = series[0].get('data') or [{}]
    item = data[0] if isinstance(data[0], dict) else {'value': data[0]}
    value = _number(item.get('value'))
    low = _number(args.get('min', series[0].get('min')))
    high = _number(args.get('max', series[0].get('max')))
    if None in (value, low, high):
        return 'fallback', 'gauge is missing the supplied value or bounds'
    plan = _base(chart, 'Gauge', ['several indicators are a Display composition, which is one picture'])
    plan.update(
        mode='shapes', shape='gauge', value=item.get('value') if isinstance(item.get('value'), float) else value,
        min=low, max=high, label=item.get('name'), fill=_palette(chart._option)[0], cache=[value, low, high], missing=0,
    )
    return 'native', plan
