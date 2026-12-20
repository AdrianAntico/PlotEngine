"""Discoverable public helper order for PlotEngine Params constructors.

Activation and primary behavior come first. Nested typed constructors come last.
Chart-construction arguments stay ahead of component helpers. This module does
not import the surface audit.
"""
ACTIVATION = ('show', 'enabled', 'enable')
GEOMETRY = ('stacked', 'smooth', 'step', 'barGap', 'horizontal')
KEEP_SERIES = frozenset(GEOMETRY)
# These ordinary fields share a native series name and also drive construction.
# Network and Transitions pass layout into the supplied-geometry engine.
# Update passes a non-string layout into composition placement.
CONSTRUCTION = {
    ('Network', 'layout'),
    ('Transitions', 'layout'),
    ('Update', 'layout'),
}
DIRECT_AXES = (
    'xAxis', 'yAxis', 'angleAxis', 'radiusAxis', 'singleAxis', 'parallelAxis',
    'xAxis3D', 'yAxis3D', 'zAxis3D',
)
PRIMARY = (
    'text', 'subtext', 'link', 'sublink', 'target', 'subtarget', 'name', 'type',
    'data', 'value', 'content', 'description', 'trigger', 'triggerOn', 'formatter',
    'formatterJS', 'orient',
)
FUNCTIONAL = (
    'axis', 'index', 'position', 'min', 'max', 'interval', 'filterMode', 'start',
    'end', 'startValue', 'endValue', 'selectedMode', 'selected', 'distance',
    'nameGap', 'nameLocation', 'nameRotate', 'inverse', 'scale', 'boundaryGap',
    'splitNumber', 'logBase', 'alignTicks', 'offset', 'precision', 'range',
    'dimension', 'calculable', 'minOpen', 'maxOpen', 'inside', 'hideOverlap',
    'disabled', 'zoomLock', 'throttle', 'realtime',
)
PRESENTATION = (
    'left', 'right', 'top', 'bottom', 'width', 'height', 'color', 'fontSize',
    'fontWeight', 'fontFamily', 'fontStyle', 'opacity', 'rotate', 'backgroundColor',
    'borderColor', 'borderWidth', 'borderRadius', 'padding', 'margin', 'itemGap',
    'itemWidth', 'itemHeight', 'align', 'verticalAlign', 'lineHeight', 'shadowBlur',
    'shadowColor', 'shadowOffsetX', 'shadowOffsetY', 'textAlign', 'textVerticalAlign',
    'textBaseline', 'itemSize', 'borderType', 'cap', 'join',
)
PREFERRED = (
    'TitleParams', 'LegendParams', 'TooltipParams', 'LabelParams', 'EndLabelParams',
    'AxisParams', 'XAxisParams', 'YAxisParams', 'AngleAxisParams', 'RadiusAxisParams',
    'SingleAxisParams', 'ParallelAxisParams', 'XAxis3DParams', 'YAxis3DParams',
    'ZAxis3DParams', 'SeriesParams', 'DataZoomParams', 'GridParams', 'Grid3DParams',
    'VisualMapParams', 'ToolboxParams', 'AriaParams', 'TextStyleParams',
)
SPECIFIC = {
    'title': ('text', 'subtext', 'link', 'sublink', 'target', 'subtarget'),
    'legend': ('data', 'orient', 'type', 'selectedMode', 'formatter', 'formatterJS'),
    'tooltip': ('trigger', 'triggerOn', 'formatter', 'formatterJS', 'valueFormatterJS', 'order', 'showContent'),
    'label': ('formatter', 'formatterJS', 'position', 'distance', 'rotate'),
    'endLabel': ('formatter', 'formatterJS', 'position', 'distance'),
    'axisLabel': ('formatter', 'formatterJS', 'rotate', 'interval', 'margin'),
    'itemStyle': ('color', 'opacity', 'borderColor', 'borderWidth', 'borderRadius'),
    'lineStyle': ('color', 'width', 'type', 'opacity'),
    'areaStyle': ('color', 'opacity', 'origin'),
    'textStyle': ('color', 'fontSize', 'fontFamily', 'fontWeight', 'fontStyle', 'align', 'verticalAlign'),
    'grid': ('left', 'right', 'top', 'bottom', 'width', 'height', 'containLabel'),
    'series': ('type', 'name', 'data', 'stack', 'smooth', 'step', 'symbol', 'symbolSize', 'barWidth', 'barGap', 'radius', 'roseType', 'center', 'layout', 'orient', 'sort'),
    'visualMap': ('type', 'min', 'max', 'range', 'calculable', 'dimension', 'orient', 'text', 'precision', 'splitNumber'),
    'toolbox': ('orient', 'itemSize', 'itemGap', 'showTitle'),
    'aria': ('description',),
    'insideZoom': ('disabled', 'filterMode', 'start', 'end', 'startValue', 'endValue', 'orient', 'minSpan', 'maxSpan', 'zoomLock', 'throttle'),
    'sliderZoom': ('filterMode', 'start', 'end', 'startValue', 'endValue', 'orient', 'minSpan', 'maxSpan', 'zoomLock', 'realtime'),
    'toolboxZoom': ('title', 'filterMode', 'icon'),
}
for _axis in DIRECT_AXES:
    SPECIFIC[_axis] = ('type', 'name', 'min', 'max', 'position', 'nameGap', 'interval', 'data')


def specific(native, fields):
    if native in SPECIFIC:
        return SPECIFIC[native]
    if 'ColorStopsParams' in fields and 'type' in fields and 'x' in fields:
        return ('type', 'x', 'y', 'x2', 'y2', 'r', 'global')
    return ()


def _rank(name, field, native, fields):
    kind = field.get('kind')
    if name.endswith('Params') or kind in ('params', 'zoom', 'collection'):
        return (6, 0)
    if name in ACTIVATION and kind in ('ordinary', 'model', 'js'):
        return (1, ACTIVATION.index(name))
    chosen = specific(native, fields)
    if name in chosen:
        return (2, chosen.index(name))
    if chosen and name in PRIMARY:
        return (3, PRIMARY.index(name))
    if name in PRIMARY:
        return (2, len(chosen) + PRIMARY.index(name))
    if name in FUNCTIONAL:
        return (3, 100 + FUNCTIONAL.index(name))
    if name in PRESENTATION:
        return (4, PRESENTATION.index(name))
    return (5, 0)


def constructor_order(native, fields):
    """Return field names in autocomplete order. Every field is kept."""
    names = list(fields)
    if native == 'dataZoom':
        return names
    if any(k in fields for k in ('ComponentsParams','NamedComponentsParams')):
        scalar = {k:v for k,v in fields.items() if v['kind'] != 'collection'}
        return constructor_order(native, scalar) + [k for k in fields if k not in scalar]
    if native == 'axis':
        head = ['axis', 'index', 'name', 'position', 'nameGap']
        if names[:5] != head:
            raise ValueError('AxisParams head is not the vectorized selector: ' + str(names[:5]))
        rest = names[5:]
        ordered = sorted(rest, key=lambda name: _rank(name, fields[name], native, fields) + (names.index(name),))
        return head + ordered
    return sorted(names, key=lambda name: _rank(name, fields[name], native, fields) + (names.index(name),))


def duplicate_pathway(name, field, option_keys, operation=None):
    """True when a chart formal repeats a helper or is the title string shortcut."""
    if operation is not None and (operation, name) in CONSTRUCTION:
        return False
    kind = field.get('kind')
    if kind == 'title':
        return True
    if kind in ('ordinary', 'js') and field.get('native') not in option_keys and name not in KEEP_SERIES:
        return True
    return False


def _core(name, field):
    return field.get('kind') in ('model', 'display', 'guide') or name in GEOMETRY


def _tail(name, field, fields, option_keys):
    if _core(name, field) or name in PREFERRED:
        return False
    ordinary = {
        item.get('native') for item in fields.values()
        if item.get('kind') in ('ordinary', 'js') and item.get('native') in option_keys
    }
    if field.get('kind') in ('ordinary', 'js') and field.get('native') in option_keys:
        return True
    return field.get('kind') == 'params' and field.get('native') in ordinary


def operation_order(original, fields, option_keys, operation=None):
    """Place construction arguments, then preferred helpers, then deeper configuration.

    ``original`` is the pre-change public formal order. Removed duplicate pathways
    are omitted. The leading construction prefix stays in that order so positional
    data, x and y calls keep their meaning. Geometry that had been buried after
    component helpers moves to the end of that prefix.
    """
    kept = [name for name in original if name in fields and not duplicate_pathway(name, fields[name], option_keys, operation)]
    missing = [name for name in fields if name not in original]
    if missing:
        raise ValueError('operation fields missing from the signature: ' + str(missing))
    leading, late, helpers = [], [], []
    seen_helper = False
    for name in kept:
        if _core(name, fields[name]) and not seen_helper:
            leading.append(name)
        elif _core(name, fields[name]):
            late.append(name)
            seen_helper = True
        else:
            seen_helper = True
            helpers.append(name)
    geometry = [name for name in late if name in GEOMETRY]
    other_late = [name for name in late if name not in GEOMETRY]
    preferred = [name for name in PREFERRED if name in helpers]
    tail = [name for name in helpers if _tail(name, fields[name], fields, option_keys)]
    rest = [name for name in helpers if name not in preferred and name not in tail]
    return leading + geometry + other_late + preferred + rest + tail


def discoverability_errors(kind, native, names, fields, option_keys):
    """Structural checks. Exact constructor order is compared separately."""
    errors = []
    if list(fields) != list(names):
        errors.append(native + ' signature order differs from its schema fields')
    if kind == 'constructors':
        expected = constructor_order(native, fields)
        if list(names) != expected:
            errors.append(native + ' helper order drifted')
        activation = [name for name in ACTIVATION if name in fields and fields[name].get('kind') in ('ordinary', 'model', 'js')]
        if native == 'axis':
            if names[:5] != ['axis', 'index', 'name', 'position', 'nameGap']:
                errors.append('AxisParams vector head drifted')
            if activation and names[5:5 + len(activation)] != activation:
                errors.append('AxisParams activation is not first after the vector head')
        elif native == 'dataZoom':
            if names[:2] != ['InsideZoomParams', 'SliderZoomParams'] or 'inside' in names or 'slider' in names:
                errors.append('DataZoomParams children drifted')
        elif activation and names[:len(activation)] != activation:
            errors.append(native + ' activation is not first: ' + str(names[:8]))
        if native != 'dataZoom':
            nested = [name for name in names if name.endswith('Params') or fields[name].get('kind') in ('params', 'zoom', 'collection')]
            if nested and names[-len(nested):] != nested:
                errors.append(native + ' nested constructors are not last')
        return errors
    for name, field in fields.items():
        if duplicate_pathway(name, field, option_keys, operation=native):
            errors.append(native + '.' + name + ' duplicates a typed helper')
    if native in ('Network', 'Transitions', 'Update') and 'layout' not in fields:
        errors.append(native + ' lost construction layout')
    core = [name for name in names if _core(name, fields[name])]
    if core and names[:len(core)] != core:
        errors.append(native + ' construction arguments are mixed with helpers')
    preferred = [name for name in names if name in PREFERRED]
    if preferred != [name for name in PREFERRED if name in fields]:
        errors.append(native + ' preferred helpers are out of order')
    tail = [name for name in names if _tail(name, fields[name], fields, option_keys)]
    if tail and names[-len(tail):] != tail:
        errors.append(native + ' option-root configuration is not last')
    for earlier, later in (('data', 'x'), ('x', 'y'), ('group', 'stacked'), ('group', 'smooth'), ('group', 'step'), ('stacked', 'smooth')):
        if earlier in fields and later in fields and names.index(earlier) > names.index(later):
            errors.append(native + ' ' + earlier + ' follows ' + later)
    if 'TitleParams' in fields and 'smooth' in fields and names.index('smooth') > names.index('TitleParams'):
        errors.append(native + ' smooth follows TitleParams')
    if 'TitleParams' in fields and 'step' in fields and names.index('step') > names.index('TitleParams'):
        errors.append(native + ' step follows TitleParams')
    if 'TitleParams' in fields and 'barGap' in fields and names.index('barGap') > names.index('TitleParams'):
        errors.append(native + ' barGap follows TitleParams')
    return errors
