"""Native PowerPoint objects for the slides/1.1 manifest.

Readers accept ``slides/1`` and ``slides/1.1``. This writer emits ``slides/1.1``.

Values are the chart's retained supplied columns. python-pptx writes the
package. Calling this module's slide functions requires the optional
``plotengine[slides]`` extra. Importing PlotEngine does not.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import os
import platform
import subprocess
import sys
import tempfile
import zipfile
from dataclasses import dataclass
from datetime import date, datetime, timezone
from io import BytesIO
from pathlib import Path

import polars as pl

from .slide_capabilities import CapabilityError
from .slide_capabilities import SlideCapabilities as _query_capabilities
from .slide_capabilities import (
    picture_reason,
    representation_for,
)
from .slide_draw import _scale_color
from .slide_draw import draw as draw_shapes
from .slide_draw import patch_chart
from .slide_plans import plan_upgraded

SLIDE_WIDTH = 12192000
SLIDE_HEIGHT = 6858000
SLIDE_MARGIN = 457200
SLIDE_CONTRACT = 'slides/1.1'
ACCEPTED_SLIDE_CONTRACTS = ('slides/1', 'slides/1.1')
CHART_NS = 'http://schemas.openxmlformats.org/drawingml/2006/chart'
SHEET_NS = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'
CUSTOM_XML_REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/customXml'
CUSTOM_XML_PROPS_REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/customXmlProps'

_FALLBACK_REASONS = {
    'Heatmap': 'heatmap cells have no native PowerPoint chart equivalent',
    'Calendar': 'calendar heatmap has no native PowerPoint chart equivalent',
    'Candles': 'python-pptx has no stock-chart writer',
    'Boxes': 'box plots have no native python-pptx writer',
    'Forest': 'interval bars have no error-bar API in python-pptx',
    'Sankey': 'Office has no sankey chart; ECharts computes the flow layout',
    'Chord': 'chord diagrams have no native PowerPoint chart equivalent',
    'Network': 'network graphs have no native PowerPoint chart equivalent',
    'Tree': 'tree diagrams have no native PowerPoint chart equivalent',
    'Treemap': 'Office chartex treemap',
    'Sunburst': 'Office chartex sunburst',
    'Parallel': 'parallel coordinates have no native PowerPoint chart equivalent',
    'Funnel': 'Office chartex funnel',
    'Gauge': 'gauge charts have no native PowerPoint chart equivalent',
    'Transitions': 'transition diagrams have no native PowerPoint chart equivalent',
    'Scene': 'process scenes have no native PowerPoint chart equivalent',
    'SurfaceViews': 'Office surfaceChart is one numeric grid; SurfaceViews is a composition of views and is not reduced to that grid',
    'Ternary': 'ternary compositions have no native PowerPoint chart equivalent',
    'Vectors': 'vector fields have no native PowerPoint chart equivalent',
    'Surface3D': '3D / ECharts-GL charts have no native PowerPoint chart equivalent',
    'Points3D': '3D / ECharts-GL charts have no native PowerPoint chart equivalent',
    'Path3D': '3D / ECharts-GL charts have no native PowerPoint chart equivalent',
    'Vectors3D': '3D / ECharts-GL charts have no native PowerPoint chart equivalent',
    'Bar3D': '3D / ECharts-GL charts have no native PowerPoint chart equivalent',
    'Choropleth': 'geographic and map charts have no native PowerPoint chart equivalent',
    'GeoPoints': 'geographic and map charts have no native PowerPoint chart equivalent',
    'GeoRoutes': 'geographic and map charts have no native PowerPoint chart equivalent',
    'GeoBubbles': 'geographic and map charts have no native PowerPoint chart equivalent',
    'FlowGL': '3D / ECharts-GL charts have no native PowerPoint chart equivalent',
    'ThemeRiver': 'theme-river charts have no native PowerPoint chart equivalent',
    'MatrixHeatmap': 'matrix heatmaps have no native PowerPoint chart equivalent',
    'PictorialBar': 'pictorial bars have no native PowerPoint chart equivalent',
    'EffectScatter': 'effect-scatter marks have no native PowerPoint chart equivalent',
    'PolarLines': 'polar charts have no native PowerPoint chart equivalent',
    'PolarBars': 'polar charts have no native PowerPoint chart equivalent',
    'PolarScatter': 'polar charts have no native PowerPoint chart equivalent',
}
_FAMILY_ALIAS = {
    'vi_sankey': 'Sankey',
    'vi_points_3d': 'Points3D',
    'vi_path_3d': 'Path3D',
    'vi_vectors_3d': 'Vectors3D',
    'echarts.scatter3D': 'Points3D',
    'transition_view': 'Transitions',
    'surface_view': 'SurfaceViews',
}
_INTERACTIVE = (
    'tooltip',
    'brush selection',
    'animation',
    'data zoom',
    'toolbox',
)


class SlidesError(Exception):
    """A slides/1 refusal. The message starts with the contract code."""

    def __init__(self, code: str, message: str):
        self.code = code
        super().__init__(code + ': ' + message)


def _require_pptx():
    try:
        import pptx  # noqa: F401
    except ImportError as error:
        raise SlidesError(
            'SLIDES_UNAVAILABLE',
            'install plotengine[slides] (python-pptx>=1.0.2,<2)',
        ) from error


def _int_emu(value, name, *, positive):
    if isinstance(value, bool) or not isinstance(value, int):
        raise SlidesError('SLIDES_FRAME', name + ' requires an integer EMU')
    if positive and value <= 0:
        raise SlidesError('SLIDES_FRAME', name + ' must be greater than 0')
    if not positive and value < 0:
        raise SlidesError('SLIDES_FRAME', name + ' must be greater than or equal to 0')
    return value


@dataclass(frozen=True)
class PptxFrameParams:
    """The component box in English Metric Units.

    914400 EMU is one inch. width and height are positive. left and top are
    nonnegative. Floats, booleans and None are refused.
    """

    left: int
    top: int
    width: int
    height: int

    def __post_init__(self):
        object.__setattr__(self, 'left', _int_emu(self.left, 'PptxFrameParams.left', positive=False))
        object.__setattr__(self, 'top', _int_emu(self.top, 'PptxFrameParams.top', positive=False))
        object.__setattr__(self, 'width', _int_emu(self.width, 'PptxFrameParams.width', positive=True))
        object.__setattr__(self, 'height', _int_emu(self.height, 'PptxFrameParams.height', positive=True))


@dataclass(frozen=True, kw_only=True)
class SlideExportParams:
    """How one component is written onto a slide.

    fallback is picture or refuse. picture is a PNG from this engine's
    renderer. title and caption draw the component's own title and caption
    inside the frame. values is display or exact. Painted data labels are the
    supplied value text in both modes, so -0.0 and a binary64 value stay
    intact. Axis ticks keep their number format.
    sidecar embeds the native chart document when true. The manifest always
    carries the document digest.
    """

    fallback: str = 'picture'
    picture: str | None = None
    title: bool = False
    caption: bool = False
    alt_text: str | None = None
    values: str = 'display'
    sidecar: bool = True

    def __post_init__(self):
        if self.fallback not in ('picture', 'refuse'):
            raise SlidesError('SLIDES_UNSUPPORTED', "SlideExportParams.fallback is 'picture' or 'refuse'")
        if self.picture is not None and (not isinstance(self.picture, str) or not self.picture):
            raise SlidesError('SLIDES_PICTURE_REQUIRED', 'SlideExportParams.picture requires a PNG path')
        for name in ('title', 'caption', 'sidecar'):
            if type(getattr(self, name)) is not bool:
                raise SlidesError('SLIDES_UNSUPPORTED', 'SlideExportParams.' + name + ' requires a boolean')
        if self.values not in ('display', 'exact'):
            raise SlidesError('SLIDES_UNSUPPORTED', "SlideExportParams.values is 'display' or 'exact'")
        if self.alt_text is not None:
            if not isinstance(self.alt_text, str):
                raise SlidesError('SLIDES_TEXT_XML', 'SlideExportParams.alt_text requires text')
            _xml_text(self.alt_text, 'component', 'alt_text')


@dataclass(frozen=True)
class SlideTargetParams:
    """An existing .pptx file and a 0-based slide index."""

    path: str
    index: int

    def __post_init__(self):
        if not isinstance(self.path, str) or not self.path:
            raise SlidesError('SLIDES_TARGET', 'SlideTargetParams.path requires a file path')
        if isinstance(self.index, bool) or not isinstance(self.index, int) or self.index < 0:
            raise SlidesError('SLIDES_TARGET', 'SlideTargetParams.index requires a nonnegative integer')


def _xml_text(value: str, component: str, part: str) -> str:
    if any(ord(char) < 32 and char not in '\t\n\r' for char in value):
        raise SlidesError('SLIDES_TEXT_XML', component + ': ' + part + ' contains a control character')
    return value


def _params(value, cls, component):
    if value is None:
        return cls() if cls is SlideExportParams else None
    if not isinstance(value, cls):
        raise SlidesError(
            'SLIDES_FRAME' if cls is PptxFrameParams else 'SLIDES_UNSUPPORTED',
            component + ': ' + cls.__name__ + ' requires ' + cls.__name__ + '(...)',
        )
    return value


def _component_kind(chart) -> str:
    children = getattr(chart, 'charts', None)
    if children:
        names = [_family_name(child) for child in children]
        if names and len(set(names)) == 1:
            return names[0]
    return _family_name(chart)


def _composition_reason(chart) -> str:
    names = [_family_name(child) for child in getattr(chart, 'charts', []) or []]
    if names and all(name in _FALLBACK_REASONS for name in names) and len(set(names)) == 1:
        return _FALLBACK_REASONS[names[0]]
    if names and any(name in _FALLBACK_REASONS for name in names):
        return 'a composition of ' + ', '.join(dict.fromkeys(names)) + ' has no single native chart'
    return 'a composition is not one native chart'


def _family_name(chart) -> str:
    recipe = getattr(chart, '_recipe', None) or {}
    family = recipe.get('family') or 'native'
    return _FAMILY_ALIAS.get(family, family)


def _component_id(chart) -> str:
    metadata = getattr(chart, '_metadata', None)
    if isinstance(metadata, dict):
        for key in ('id', 'component_id'):
            value = metadata.get(key)
            if isinstance(value, str) and value:
                return value
    recipe = getattr(chart, '_recipe', None) or {}
    args = recipe.get('args') or {}
    if isinstance(args.get('id'), str) and args['id']:
        return args['id']
    ident = getattr(chart, 'id', None)
    if isinstance(ident, str) and ident:
        return ident
    return _family_name(chart)


def _engine_commit():
    here = Path(__file__).resolve()
    for parent in here.parents:
        if (parent / '.git').exists():
            try:
                return subprocess.check_output(
                    ['git', '-C', str(parent), 'rev-parse', 'HEAD'],
                    text=True,
                    stderr=subprocess.DEVNULL,
                ).strip()
            except (OSError, subprocess.CalledProcessError):
                return None
    return None


def _axis(node):
    if isinstance(node, list):
        return node[0] if node and isinstance(node[0], dict) else {}
    return node if isinstance(node, dict) else {}


def _series_list(option):
    series = option.get('series') or []
    if isinstance(series, dict):
        return [series]
    return [item for item in series if isinstance(item, dict)]


def _frame_of(chart):
    recipe = getattr(chart, '_recipe', None) or {}
    name = recipe.get('data') or 'data'
    datasets = getattr(chart, '_datasets', None) or {}
    frame = datasets.get(name)
    if frame is None and len(datasets) == 1:
        frame = next(iter(datasets.values()))
    return frame


def _number(value):
    if value is None:
        return None
    if isinstance(value, bool):
        return None
    if isinstance(value, int):
        return float(value)
    if isinstance(value, float):
        if not math.isfinite(value):
            return None
        return value
    return None


def _label(value):
    if value is None:
        return ''
    if isinstance(value, float):
        return repr(value)
    if isinstance(value, (date, datetime)):
        return value.isoformat()
    return str(value)


def _posix(value):
    if isinstance(value, datetime):
        if value.tzinfo is None:
            value = value.replace(tzinfo=timezone.utc)
        return value.timestamp()
    if isinstance(value, date):
        return datetime(value.year, value.month, value.day, tzinfo=timezone.utc).timestamp()
    return _number(value)


def _solid_color(value, notes):
    if isinstance(value, str) and value.startswith('#') and len(value) in (4, 7):
        text = value[1:]
        if len(text) == 3:
            text = ''.join(char * 2 for char in text)
        try:
            return tuple(int(text[i:i + 2], 16) for i in (0, 2, 4))
        except ValueError:
            return None
    if isinstance(value, dict):
        stops = value.get('colorStops') or []
        if stops and isinstance(stops[-1], dict):
            if 'gradient fill represented by its final color stop' not in notes:
                notes.append('gradient fill represented by its final color stop')
            return _solid_color(stops[-1].get('color'), notes)
    return None


def _palette(option):
    colors = option.get('color') or []
    if isinstance(colors, str):
        colors = [colors]
    return [color for color in colors if isinstance(color, str)]


def _js_nodes(value, path=()):
    from .core import JS
    found = []
    if isinstance(value, JS):
        found.append((path, value))
    elif isinstance(value, dict):
        for key, item in value.items():
            found.extend(_js_nodes(item, path + (key,)))
    elif isinstance(value, list):
        for index, item in enumerate(value):
            found.extend(_js_nodes(item, path + (index,)))
    return found


def _blocking_formatters(option):
    """JS formatters block a native chart. The library calendar-day label does not."""
    blocked = []
    for path, node in _js_nodes(option):
        if not path or path[-1] not in ('formatter', 'valueFormatter'):
            continue
        script = getattr(node, 'javascript', '') or ''
        if 'viCalendarDate' in script:
            continue
        blocked.append(path)
    return blocked


def _color_visual_map(option):
    maps = option.get('visualMap')
    if not maps:
        return False
    if isinstance(maps, dict):
        maps = [maps]
    for item in maps:
        if not isinstance(item, dict):
            continue
        if item.get('id') in ('vi-theme-value', 'vi-size'):
            continue
        inbound = item.get('inRange') or {}
        if 'color' in inbound or 'symbolSize' not in inbound:
            return True
    return False


def _mark(series, key):
    return any(isinstance(item.get(key), (dict, list)) and item.get(key) for item in series)


def _explicit_limit(axis, key):
    value = axis.get(key)
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        return None
    if isinstance(value, float) and not math.isfinite(value):
        return None
    return float(value)


def _simple_format(formatter, notes):
    if formatter is None or not isinstance(formatter, str) or formatter in ('{value}', '{c}', '{b}'):
        return None
    text = formatter.strip()
    if text in ('{value}%', '{c}%', '0%', '0.00%'):
        return '0%'
    if text in ('#,##0', '{value:,.0f}', '#,##0.00'):
        return '#,##0' if '00' not in text else '#,##0.00'
    if text.startswith('0.') and set(text) <= set('0.'):
        return text
    notes.append('number format left as General (' + text + ')')
    return None


def _legend_place(legend):
    if not isinstance(legend, dict) or legend.get('show') is False:
        return None
    if legend.get('orient') == 'vertical' and legend.get('left') in ('left', 0):
        return 'LEFT'
    if legend.get('orient') == 'vertical' and legend.get('right') in ('right', 0):
        return 'RIGHT'
    if legend.get('top') in ('top', 0) and legend.get('bottom') in (None, 'auto'):
        return 'TOP'
    if legend.get('show') is True or legend.get('bottom') not in (None, 'auto') or legend.get('left') == 'center':
        return 'BOTTOM'
    return 'BOTTOM' if legend.get('show') is not False else None


def _style(series, index, option, notes):
    item = series.get('itemStyle') if isinstance(series.get('itemStyle'), dict) else {}
    line = series.get('lineStyle') if isinstance(series.get('lineStyle'), dict) else {}
    area = series.get('areaStyle') if isinstance(series.get('areaStyle'), dict) else {}
    color = _solid_color(item.get('color'), notes) or _solid_color(line.get('color'), notes) or _solid_color(area.get('color'), notes)
    if color is None:
        palette = _palette(option)
        if palette:
            color = _solid_color(palette[index % len(palette)], notes)
    width = line.get('width')
    if isinstance(width, bool) or not isinstance(width, (int, float)) or not math.isfinite(float(width) if isinstance(width, (int, float)) else 0):
        width = None
    label = series.get('label') if isinstance(series.get('label'), dict) else {}
    show_symbol = series.get('showSymbol') is True
    size = series.get('symbolSize')
    if isinstance(size, bool) or not isinstance(size, (int, float)) or not math.isfinite(float(size)):
        size = None
    markers = show_symbol and (size is None or size > 0)
    return {
        'color': color,
        'width': None if width is None else float(width),
        'markers': markers,
        'marker_size': None if size is None else int(max(2, min(72, round(float(size) * 0.75)))),
        'smooth': series.get('smooth') is True,
        'labels': label.get('show') is True,
        'area': bool(area),
    }


def _partitions(frame, group):
    if not group or group not in frame.columns:
        return [frame]
    return frame.partition_by(group, maintain_order=True)


def _align_categories(parts, x_name, y_name):
    sequences = []
    for part in parts:
        sequences.append(list(zip(part[x_name].to_list(), part[y_name].to_list())))
    labels = [[_label(x) for x, _ in seq] for seq in sequences]
    if labels and all(item == labels[0] for item in labels):
        columns = [[_number(y) for _, y in seq] for seq in sequences]
        missing = sum(value is None for column in columns for value in column)
        return labels[0], columns, missing
    order = []
    seen = set()
    for seq in sequences:
        for x, _ in seq:
            label = _label(x)
            if label not in seen:
                seen.add(label)
                order.append(label)
    columns = []
    missing = 0
    for seq in sequences:
        mapping = {}
        for x, y in seq:
            label = _label(x)
            if label in mapping:
                return None
            mapping[label] = _number(y)
        column = []
        for label in order:
            value = mapping.get(label)
            if label not in mapping or value is None and label not in mapping:
                missing += 1
                column.append(None)
            else:
                if mapping[label] is None:
                    missing += 1
                column.append(mapping[label])
        columns.append(column)
    return order, columns, missing


def _not_represented(option, notes):
    dropped = list(_INTERACTIVE)
    maps = option.get('visualMap')
    items = maps if isinstance(maps, list) else [maps] if isinstance(maps, dict) else []
    if any(isinstance(item, dict) and item.get('id') == 'vi-theme-value' for item in items):
        dropped.append('value-colored line gradient (visualMap vi-theme-value)')
    for note in notes:
        if note not in dropped:
            dropped.append(note)
    if any(isinstance(series, dict) and isinstance(series.get('endLabel'), dict) and series['endLabel'].get('show') for series in _series_list(option)):
        dropped.append('series end labels')
    return dropped


def _resolve_family(chart):
    """Public family for a chart whose recipe still says native."""
    family = _family_name(chart)
    if family != 'native':
        return family
    option = getattr(chart, '_option', None) or {}
    series = _series_list(option)
    types = {item.get('type') for item in series}
    coords = {item.get('coordinateSystem') for item in series}
    if types == {'effectScatter'}:
        return 'EffectScatter'
    if 'pictorialBar' in types:
        return 'PictorialBar'
    if 'themeRiver' in types:
        return 'ThemeRiver'
    if 'sankey' in types:
        return 'Sankey'
    if 'graph' in types:
        return 'Network'
    if 'treemap' in types:
        return 'Treemap'
    if 'sunburst' in types:
        return 'Sunburst'
    if 'funnel' in types:
        return 'Funnel'
    if 'gauge' in types:
        return 'Gauge'
    if 'boxplot' in types:
        return 'Boxes'
    if types == {'candlestick'}:
        return 'Candles'
    if 'calendar' in option and 'heatmap' in types:
        return 'Calendar'
    if 'matrix' in coords:
        return 'MatrixHeatmap'
    if 'heatmap' in types:
        return 'Heatmap'
    if 'geo' in coords or isinstance(option.get('geo'), (dict, list)):
        if 'lines' in types:
            return 'GeoRoutes'
        if 'map' in types:
            return 'Choropleth'
        return 'GeoBubbles'
    if 'polar' in coords or 'polar' in option or 'angleAxis' in option:
        if 'bar' in types:
            return 'PolarBars'
        if 'scatter' in types:
            return 'PolarScatter'
        return 'PolarLines'
    if 'flowGL' in types:
        return 'FlowGL'
    if 'bar3D' in types:
        return 'Bar3D'
    if 'scatter3D' in types:
        return 'Points3D'
    if 'line3D' in types:
        return 'Path3D'
    if 'surface' in types:
        return 'Surface3D'
    if any(item.get('id') == 'vi:interval' for item in series):
        return 'Forest'
    if any(item.get('id') == 'supplied-compositions' for item in series):
        return 'Ternary'
    if any(item.get('id') == 'supplied-vectors' for item in series):
        return 'Vectors'
    if 'tree' in types:
        return 'Tree'
    if 'parallel' in option:
        return 'Parallel'
    if 'chord' in types:
        return 'Chord'
    return 'PlotOption'


def _mark_status(series):
    """none, area, point, other, or constant."""
    if _mark(series, 'markArea'):
        return 'area', []
    if _mark(series, 'markPoint'):
        return 'point', []
    specs = []
    found = False
    for item in series:
        mark = item.get('markLine')
        if not mark:
            continue
        found = True
        data = mark.get('data') if isinstance(mark, dict) else None
        if not isinstance(data, list) or not data:
            return 'other', []
        for entry in data:
            if not isinstance(entry, dict):
                return 'other', []
            axes = [key for key in ('xAxis', 'yAxis') if key in entry]
            if len(axes) != 1 or entry.get('type') not in (None,):
                return 'other', []
            value = _number(entry[axes[0]])
            if value is None:
                return 'other', []
            label = entry.get('name')
            if not isinstance(label, str) or not label:
                label = 'origin' if axes[0] == 'yAxis' and value == 0 else axes[0]
            specs.append({'axis': 'y' if axes[0] == 'yAxis' else 'x', 'value': entry[axes[0]] if isinstance(entry[axes[0]], float) else value, 'label': label})
    if not found:
        return 'none', []
    return 'constant', specs


def _color_scale(option):
    maps = option.get('visualMap')
    if not maps:
        return None
    if isinstance(maps, dict):
        maps = [maps]
    for item in maps:
        if not isinstance(item, dict) or item.get('id') in ('vi-theme-value', 'vi-size'):
            continue
        inbound = item.get('inRange') or {}
        if 'color' not in inbound:
            continue
        colors = inbound.get('color') or []
        if isinstance(colors, str):
            colors = [colors]
        stops = []
        for color in colors:
            rgb = _solid_color(color, [])
            if rgb:
                stops.append(rgb)
        if not stops:
            continue
        return {
            'kind': 'piecewise' if item.get('type') == 'piecewise' else 'continuous',
            'min': item.get('min'),
            'max': item.get('max'),
            'stops': stops,
            'categories': list(item.get('categories') or []),
            'dimension': item.get('dimension'),
        }
    return None


def _attach_references(plan, specs):
    if plan.get('mode') != 'xy' or not specs:
        return plan
    xs = [point[0] for entry in plan['series'] for point in entry['points']]
    ys = [point[1] for entry in plan['series'] for point in entry['points']]
    if not xs:
        return plan
    xmin, xmax = min(xs), max(xs)
    ymin, ymax = min(ys), max(ys)
    if xmin == xmax:
        xmin -= 1.0
        xmax += 1.0
    if ymin == ymax:
        ymin -= 1.0
        ymax += 1.0
    names = []
    for spec in specs:
        if spec['axis'] == 'y':
            points = [(xmin, spec['value']), (xmax, spec['value'])]
        else:
            points = [(spec['value'], ymin), (spec['value'], ymax)]
        name = 'reference:' + spec['label']
        names.append(name)
        style = {'color': (100, 116, 139), 'width': 1.25, 'markers': False, 'marker_size': None, 'smooth': False, 'labels': False, 'area': False}
        plan['series'].append({'name': name, 'points': points, 'style': style})
        plan.setdefault('cache', [])
        plan['cache'].extend([points[0][0], points[1][0], points[0][1], points[1][1]])
        workbook = list(plan.get('workbook') or [])
        for point in points:
            workbook.extend(point)
        plan['workbook'] = workbook
    plan['references'] = names
    note = 'constant reference lines are extra series'
    if note not in plan['not_represented']:
        plan['not_represented'] = list(plan['not_represented']) + [note]
    return plan


def _step_points(points, mode):
    if len(points) < 2:
        return list(points)
    built = [points[0]]
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        if mode == 'start':
            built.append((x0, y1))
            built.append((x1, y1))
        elif mode == 'middle':
            mid = (x0 + x1) / 2.0
            built.append((mid, y0))
            built.append((mid, y1))
        else:
            built.append((x1, y0))
            built.append((x1, y1))
    return built


def _apply_step(plan, mode):
    cache, workbook = [], []
    for entry in plan['series']:
        entry['points'] = _step_points(entry['points'], mode)
        cache.extend(point[0] for point in entry['points'])
        cache.extend(point[1] for point in entry['points'])
        for point in entry['points']:
            workbook.extend(point)
        entry['style'] = dict(entry['style'], markers=False)
    plan['cache'] = cache
    plan['workbook'] = workbook
    plan['chart'] = 'XY_SCATTER_LINES_NO_MARKERS'
    if 'derived step vertices' not in plan['not_represented']:
        plan['not_represented'] = list(plan['not_represented']) + ['derived step vertices']
    return plan


def _plot_of(item):
    if item.get('type') == 'bar':
        return 'bar'
    if item.get('type') == 'line' and item.get('areaStyle'):
        return 'area'
    if item.get('type') == 'line':
        return 'line'
    return item.get('type') or 'other'


def _inline_cartesian(option):
    """Translate unambiguous inline category series for the ordinary slide planner."""
    from .core import Chart
    series = _series_list(option)
    kinds = {s.get("type") for s in series}
    if kinds not in ({"bar"}, {"line"}) or option.get("dataset") or option.get("timeline"):
        return None
    axes = [_axis(option.get(k)) for k in ("xAxis", "yAxis")]
    horizontal = axes[1].get("type") == "category"
    category, value = axes[::-1] if horizontal else axes
    labels = category.get("data")
    if (category.get("type") != "category" or value.get("type", "value") != "value"
            or not isinstance(labels, list) or not labels or (horizontal and kinds == {"line"})
            or any(not isinstance(v, (str, int, float)) for v in labels)
            or any(axis.get("inverse") for axis in axes)):
        return None
    columns = {"Category": [str(label) for label in labels]}
    items = []
    for i, item in enumerate(series):
        values = item.get("data")
        if (not isinstance(values, list) or len(values) != len(labels)
                or item.get("encode") or item.get("coordinateSystem") not in (None, "cartesian2d")
                or any(v is not None and type(v) not in (int, float) for v in values)):
            return None
        key = f"Series {i + 1}"
        columns[key] = pl.Series(key, values, dtype=pl.Float64)
        encode = dict(x=key, y="Category") if horizontal else dict(x="Category", y=key)
        items.append(dict(item, encode=encode))
    family = "Bars" if kinds == {"bar"} else "Lines"
    return Chart(dict(option, series=items), datasets={"data": pl.DataFrame(columns)},
                 recipe={"family": family, "args": {"orientation": "horizontal" if horizontal else "vertical"}})


def _plan_native(chart):
    """Return ('native', plan) or ('fallback', reason)."""
    option = chart._option
    recipe = chart._recipe or {}
    family = _resolve_family(chart)
    if family == "PlotOption" and not getattr(chart, "_frames", None):
        inline = _inline_cartesian(option)
        if inline is not None:
            return _plan_native(inline)
    args = recipe.get("args") or {}
    mapping = recipe.get('mapping') or {}
    series = _series_list(option)
    notes = []
    if getattr(chart, '_frames', None):
        return 'fallback', 'animated or evolution frames have no native slide chart in v1; only one authored frame could be native'
    upgraded = plan_upgraded(chart, family)
    if upgraded is not None:
        if upgraded[0] == 'native' and upgraded[1].get('editability_class') == 'native-chart':
            blocked = [path for path in _blocking_formatters(option) if 'tooltip' not in path]
            if blocked:
                return 'fallback', 'resolved option uses a JS callback formatter'
        return upgraded
    if family in _FALLBACK_REASONS:
        return 'fallback', _FALLBACK_REASONS[family]
    if _blocking_formatters(option):
        return 'fallback', 'resolved option uses a JS callback formatter'
    if any('viCalendarDate' in (getattr(node, 'javascript', '') or '') for _, node in _js_nodes(option)):
        notes.append('calendar-day JavaScript axis labels; dates are written as category labels')
    mark_status, mark_specs = _mark_status(series)
    if mark_status == 'area':
        return 'fallback', 'markArea band has no native chart equivalent'
    if mark_status == 'point':
        return 'fallback', 'markPoint has no native chart equivalent'
    if mark_status == 'other':
        return 'fallback', 'markLine has no native chart equivalent'
    if any(item.get(key) not in (None, 0) for item in series for key in ('yAxisIndex', 'xAxisIndex')):
        return 'fallback', 'secondary y-axis has no verified native mapping in v1'
    if any(item.get('coordinateSystem') not in (None, 'cartesian2d') for item in series):
        return 'fallback', 'non-cartesian coordinates have no native PowerPoint chart equivalent'
    step_value = args.get('step')
    for item in series:
        if item.get('step') not in (None, False):
            step_value = item.get('step')
    rose = args.get('rose')
    if rose not in (None, False) or any(item.get('roseType') for item in series):
        return 'fallback', 'rose pie has no native PowerPoint chart equivalent'
    kinds = set()
    for item in series:
        if item.get('type') == 'bar':
            kinds.add('bar')
        elif item.get('type') == 'line' and item.get('areaStyle'):
            kinds.add('area')
        elif item.get('type') == 'line':
            kinds.add('line')
        elif item.get('type') == 'scatter':
            kinds.add('scatter')
        elif item.get('type') == 'pie':
            kinds.add('pie')
        elif item.get('type') == 'radar':
            kinds.add('radar')
        elif item.get('type') == 'custom':
            kinds.add('custom')
        else:
            kinds.add(item.get('type') or 'other')
    if 'bar' in kinds and 'area' in kinds:
        return 'fallback', 'single-axis line and bar combination has no verified native plot in v1'
    color_scale = _color_scale(option)
    if color_scale and family != 'Points' and 'scatter' not in kinds:
        return 'fallback', 'visualMap color encoding has no native chart equivalent'
    if 'polar' in option or 'angleAxis' in option:
        return 'fallback', 'polar or rose variant has no native PowerPoint chart equivalent'
    frame = _frame_of(chart)
    if frame is None:
        return 'fallback', 'chart has no retained supplied dataset'
    kind = args.get('kind')
    if family == 'Distribution' and kind in ('ridge', 'violin'):
        return 'fallback', kind + ' distribution has no native PowerPoint chart equivalent'
    if family == 'Diagnostics' and kind not in ('calibration', 'roc', 'residuals'):
        return 'fallback', 'Diagnostics kind ' + str(kind) + ' is not a plain scatter or line'
    x_axis = _axis(option.get('xAxis'))
    y_axis = _axis(option.get('yAxis'))
    title = option.get('title') if isinstance(option.get('title'), dict) else {}
    text_style = option.get('textStyle') if isinstance(option.get('textStyle'), dict) else {}
    formatter = (x_axis.get('axisLabel') or {}).get('formatter') if isinstance(x_axis.get('axisLabel'), dict) else None
    if not isinstance(formatter, str):
        formatter = (y_axis.get('axisLabel') or {}).get('formatter') if isinstance(y_axis.get('axisLabel'), dict) else None
    number_format = _simple_format(formatter if isinstance(formatter, str) else None, notes)
    plan = {
        'family': family,
        'notes': notes,
        'not_represented': _not_represented(option, notes),
        'title': title.get('text') if isinstance(title.get('text'), str) and title.get('text') else None,
        'caption': title.get('subtext') if isinstance(title.get('subtext'), str) and title.get('subtext') else None,
        'legend': _legend_place(option.get('legend') if isinstance(option.get('legend'), dict) else {}),
        'font_family': text_style.get('fontFamily') if isinstance(text_style.get('fontFamily'), str) else None,
        'font_size': text_style.get('fontSize') if isinstance(text_style.get('fontSize'), (int, float)) and not isinstance(text_style.get('fontSize'), bool) else None,
        'x_title': x_axis.get('name') if isinstance(x_axis.get('name'), str) else None,
        'y_title': y_axis.get('name') if isinstance(y_axis.get('name'), str) else None,
        'x_min': _explicit_limit(x_axis, 'min'),
        'x_max': _explicit_limit(x_axis, 'max'),
        'y_min': _explicit_limit(y_axis, 'min'),
        'y_max': _explicit_limit(y_axis, 'max'),
        'number_format': number_format,
        'gap_width': None,
        'hole': None,
        'histogram_note': None,
    }
    if color_scale and family == 'Points':
        color_name = args.get('color_by')
        if not isinstance(color_name, str):
            dimension = color_scale.get('dimension')
            if isinstance(dimension, str):
                color_name = dimension
            elif isinstance(dimension, int) and 0 <= dimension < len(frame.columns):
                color_name = frame.columns[dimension]
        if not isinstance(color_name, str) or color_name not in frame.columns:
            return 'fallback', 'visualMap color encoding has no retained colour column'
        plan['_color_scale'] = color_scale
        plan['_color_name'] = color_name
        if 'continuous colour legend' not in notes:
            notes.append('continuous colour legend')
            plan['not_represented'] = list(plan['not_represented']) + ['continuous colour legend']
    group = args.get('group') or mapping.get('group')
    if family == 'Histogram':
        built = _histogram_plan(frame, mapping, plan)
    elif family == 'Pie':
        built = _pie_plan(frame, mapping, args, series, option, plan)
    elif family == 'Radar':
        built = _radar_plan(frame, mapping, series, option, plan)
    elif family == 'Distribution' and kind == 'histogram':
        built = _distribution_histogram(frame, mapping, series, option, plan)
    elif family in ('Lines', 'Areas', 'Bars', 'Points', 'Distribution', 'Diagnostics'):
        built = _cartesian_plan(chart, frame, family, kind, args, series, option, group, plan)
    else:
        return 'fallback', family + ' has no native PowerPoint chart mapping in v1'
    if built[0] != 'native':
        return built
    plan = built[1]
    if mark_specs:
        if plan.get('mode') == 'xy':
            plan = _attach_references(plan, mark_specs)
        else:
            return 'fallback', 'markLine has no native chart equivalent'
    if step_value not in (None, False):
        if plan.get('mode') == 'xy':
            plan = _apply_step(plan, 'end' if step_value is True else step_value)
        else:
            return 'fallback', 'step lines have no native PowerPoint chart equivalent'
    return 'native', plan


def _histogram_plan(frame, mapping, plan):
    lower = mapping.get('Lower') or mapping.get('lower')
    upper = mapping.get('Upper') or mapping.get('upper')
    count = mapping.get('Count') or mapping.get('count')
    if not all(isinstance(name, str) and name in frame.columns for name in (lower, upper, count)):
        return 'fallback', 'histogram is missing retained lower, upper or count columns'
    labels = []
    values = []
    missing = 0
    for lo, hi, height in zip(frame[lower].to_list(), frame[upper].to_list(), frame[count].to_list()):
        labels.append('[' + _label(lo) + ', ' + _label(hi) + ')')
        number = _number(height)
        if number is None:
            missing += 1
        values.append(number)
    plan.update(mode='category', chart='COLUMN_CLUSTERED', categories=labels, gap_width=0,
                histogram_note='bins are categories of the form [lower, upper), not a numeric axis',
                series=[{'name': 'Count', 'values': values, 'style': {'color': None, 'width': None, 'markers': False, 'marker_size': None, 'smooth': False, 'labels': False, 'area': False}}],
                missing=missing)
    plan['not_represented'] = list(plan['not_represented']) + [plan['histogram_note']]
    return 'native', plan


def _pie_plan(frame, mapping, args, series, option, plan):
    label = mapping.get('LabelVar') or mapping.get('label')
    value = mapping.get('ValueVar') or mapping.get('value')
    if not all(isinstance(name, str) and name in frame.columns for name in (label, value)):
        return 'fallback', 'pie is missing retained label or value columns'
    hole = args.get('hole') or 0
    if isinstance(series, list) and series:
        radius = series[0].get('radius')
        if isinstance(radius, (list, tuple)) and radius:
            text = str(radius[0]).rstrip('%')
            try:
                parsed = float(text)
            except ValueError:
                parsed = 0
            if parsed > 0:
                hole = parsed
    labels = [_label(item) for item in frame[label].to_list()]
    values = []
    missing = 0
    for item in frame[value].to_list():
        number = _number(item)
        if number is None:
            missing += 1
        values.append(number)
    style = _style(series[0] if series else {}, 0, option, plan['notes'])
    plan.update(mode='category', chart='DOUGHNUT' if hole else 'PIE', categories=labels, hole=int(hole) if hole else None,
                series=[{'name': series[0].get('name') if series else value, 'values': values, 'style': style}],
                missing=missing, point_colors=True)
    return 'native', plan


def _radar_plan(frame, mapping, series, option, plan):
    variables = mapping.get('variables')
    if not isinstance(variables, (list, tuple)) or not all(isinstance(name, str) and name in frame.columns for name in variables):
        return 'fallback', 'radar is missing retained variable columns'
    label = mapping.get('label')
    names = frame[label].to_list() if isinstance(label, str) and label in frame.columns else [f'Row {i + 1}' for i in range(frame.height)]
    columns = []
    missing = 0
    styles = []
    source = series[0].get('data') if series else []
    for index in range(frame.height):
        column = []
        for name in variables:
            number = _number(frame[name][index])
            if number is None:
                missing += 1
            column.append(number)
        columns.append({'name': _label(names[index]), 'values': column, 'style': _style(series[0] if series else {}, index, option, plan['notes'])})
        styles.append(columns[-1]['style'])
    filled = any(item.get('area') for item in styles) or any(isinstance(item, dict) and item.get('areaStyle') for item in (source if isinstance(source, list) else []))
    markers = any(item.get('markers') for item in styles) or not filled
    chart_name = 'RADAR_FILLED' if filled else 'RADAR_MARKERS' if markers else 'RADAR'
    plan.update(mode='category', chart=chart_name, categories=[str(name) for name in variables], series=columns, missing=missing)
    plan['not_represented'] = list(plan['not_represented']) + ['radar indicator bounds are not separate PowerPoint axes; values are the supplied numbers']
    return 'native', plan


def _distribution_histogram(frame, mapping, series, option, plan):
    x_name = mapping.get('XVar') or mapping.get('x')
    y_name = mapping.get('YVar') or mapping.get('y')
    if isinstance(y_name, list):
        y_name = y_name[0]
    if not all(isinstance(name, str) and name in frame.columns for name in (x_name, y_name)):
        return 'fallback', 'distribution histogram is missing retained x or y columns'
    labels = [_label(item) for item in frame[x_name].to_list()]
    values = []
    missing = 0
    for item in frame[y_name].to_list():
        number = _number(item)
        if number is None:
            missing += 1
        values.append(number)
    style = _style(series[0] if series else {}, 0, option, plan['notes'])
    plan.update(mode='category', chart='COLUMN_CLUSTERED', categories=labels, gap_width=0,
                histogram_note='distribution histogram categories are the supplied x labels, not a numeric axis',
                series=[{'name': series[0].get('name') if series else y_name, 'values': values, 'style': style}],
                missing=missing)
    plan['not_represented'] = list(plan['not_represented']) + [plan['histogram_note']]
    return 'native', plan


def _cartesian_plan(chart, frame, family, kind, args, series, option, group, plan):
    if not series:
        return 'fallback', 'chart has no series'
    encode = series[0].get('encode') if isinstance(series[0].get('encode'), dict) else {}
    horizontal = args.get('orientation') == 'horizontal'
    x_name = encode.get('x')
    y_name = encode.get('y')
    if isinstance(y_name, list):
        y_name = y_name[0] if y_name else None
    if not isinstance(x_name, str) or not isinstance(y_name, str):
        mapping = (chart._recipe or {}).get('mapping') or {}
        x_name = x_name if isinstance(x_name, str) else mapping.get('XVar') or mapping.get('x')
        y_raw = mapping.get('YVar') or mapping.get('y')
        y_name = y_name if isinstance(y_name, str) else (y_raw[0] if isinstance(y_raw, list) and y_raw else y_raw)
    if not isinstance(x_name, str) or x_name not in frame.columns or not isinstance(y_name, str) or y_name not in frame.columns:
        return 'fallback', 'cartesian chart is missing retained x or y columns'
    size_name = args.get('size_by')
    if family == 'Points' and isinstance(size_name, str) and size_name in frame.columns:
        return _bubble_plan(frame, x_name, y_name, size_name, series, option, group, plan)
    parts = _partitions(frame, group)
    if len(parts) != len(series) and group:
        # One series per y column inside each group is represented by datasetIndex.
        pass
    x_type = _axis(option.get('xAxis')).get('type')
    date_x = frame[x_name].dtype == pl.Date
    numeric_x = frame[x_name].dtype.is_numeric()
    category = family in ('Bars', 'Areas') or x_type == 'category' or (family == 'Lines' and date_x) or (family == 'Distribution' and kind == 'histogram')
    if family == 'Points' and not numeric_x:
        return 'fallback', 'categorical points have no native XY axis'
    if family == 'Lines' and date_x:
        category = True
    if family in ('Lines', 'Points', 'Diagnostics', 'Distribution') and not category and (numeric_x or x_type in ('value', 'time')):
        return _xy_plan(frame, x_name, y_name, series, option, group, plan, markers_default=family == 'Points', no_markers=family in ('Distribution', 'Diagnostics') or kind == 'density')
    # Category geometry, including area charts and date lines.
    selected = []
    for index, item in enumerate(series):
        item_encode = item.get('encode') if isinstance(item.get('encode'), dict) else {}
        sx = item_encode.get('x') if isinstance(item_encode.get('x'), str) else x_name
        sy = item_encode.get('y') if isinstance(item_encode.get('y'), str) else y_name
        if horizontal:
            cat_name, val_name = sy, sx
        else:
            cat_name, val_name = sx, sy
        part_index = item.get('datasetIndex', 0)
        if not isinstance(part_index, int) or part_index < 0 or part_index >= len(parts):
            part_index = 0
        selected.append((item, parts[part_index], cat_name, val_name, index))
    if horizontal:
        plan['x_title'], plan['y_title'] = plan['y_title'], plan['x_title']
        plan['x_min'], plan['y_min'] = plan['y_min'], plan['x_min']
        plan['x_max'], plan['y_max'] = plan['y_max'], plan['x_max']
    aligned = _align_categories([part for _, part, _, _, _ in selected], selected[0][2], selected[0][3]) if len({(cat, val) for _, _, cat, val, _ in selected}) == 1 else None
    built = []
    missing = 0
    if aligned is not None and all(item[2] == selected[0][2] and item[3] == selected[0][3] for item in selected):
        labels, columns, missing = aligned
        if labels is None:
            return 'fallback', 'grouped categories repeat within a series and do not share one order'
        for item, column in zip(selected, columns):
            built.append({'name': str(item[0].get('name') or item[3]), 'values': column, 'style': _style(item[0], item[4], option, plan['notes']), 'plot': _plot_of(item[0])})
    else:
        labels = None
        for item, part, cat_name, val_name, index in selected:
            cats = [_label(value) for value in part[cat_name].to_list()]
            vals = []
            for value in part[val_name].to_list():
                number = _number(value)
                if number is None:
                    missing += 1
                vals.append(number)
            if labels is None:
                labels = cats
            elif cats != labels:
                return 'fallback', 'category series do not share one category order'
            built.append({'name': str(item.get('name') or val_name), 'values': vals, 'style': _style(item, index, option, plan['notes']), 'plot': _plot_of(item)})
    stacked = any(item.get('stack') for item in series) or args.get('stack') not in (None, False)
    percent = any(str(item.get('stack')) in ('percent', '100', '100%') for item in series) or args.get('percent') is True
    markers = any(entry['style']['markers'] for entry in built) and family == 'Lines'
    if family == 'Bars' or 'bar' in {item.get('type') for item in series}:
        chart_type = ('BAR_' if horizontal else 'COLUMN_') + ('STACKED_100' if percent else 'STACKED' if stacked else 'CLUSTERED')
    elif family == 'Areas' or any(item.get('areaStyle') for item in series):
        chart_type = 'AREA_STACKED_100' if percent else 'AREA_STACKED' if stacked else 'AREA'
    else:
        if percent and markers:
            chart_type = 'LINE_MARKERS_STACKED_100'
        elif percent:
            chart_type = 'LINE_STACKED_100'
        elif stacked and markers:
            chart_type = 'LINE_MARKERS_STACKED'
        elif stacked:
            chart_type = 'LINE_STACKED'
        elif markers:
            chart_type = 'LINE_MARKERS'
        else:
            chart_type = 'LINE'
    if family == 'Distribution' and kind == 'histogram':
        chart_type = 'COLUMN_CLUSTERED'
        plan['gap_width'] = 0
    plan.update(mode='category', chart=chart_type, categories=labels or [], series=built, missing=missing)
    plots = [entry.get('plot') for entry in built]
    if 'bar' in plots and 'line' in plots:
        plan['combo'] = True
        plan['series_plots'] = plots
        plan['pptx_type'] = 'COMBO_BAR_LINE' if chart_type.startswith('BAR_') else 'COMBO_COLUMN_LINE'
    return 'native', plan


def _xy_plan(frame, x_name, y_name, series, option, group, plan, *, markers_default, no_markers):
    parts = _partitions(frame, group)
    built = []
    missing = 0
    signed = 0
    cache = []
    workbook = []
    for index, item in enumerate(series):
        encode = item.get('encode') if isinstance(item.get('encode'), dict) else {}
        sx = encode.get('x') if isinstance(encode.get('x'), str) else x_name
        sy = encode.get('y') if isinstance(encode.get('y'), str) else y_name
        part_index = item.get('datasetIndex', 0)
        if not isinstance(part_index, int) or part_index < 0 or part_index >= len(parts):
            part_index = min(index, len(parts) - 1)
        part = parts[part_index]
        points = []
        xs = []
        ys = []
        fills = []
        color_name = plan.get('_color_name')
        color_scale = plan.get('_color_scale')
        color_values = part[color_name].to_list() if color_name and color_name in part.columns else None
        rows = list(zip(part[sx].to_list(), part[sy].to_list()))
        for offset, (x_value, y_value) in enumerate(rows):
            if part[sx].dtype == pl.Datetime or isinstance(x_value, datetime):
                x_number = _posix(x_value)
            else:
                x_number = _number(x_value)
            y_number = _number(y_value)
            if x_number is None or y_number is None:
                missing += 1
                continue
            points.append((x_number, y_number))
            xs.append(x_number)
            ys.append(y_number)
            if color_values is not None:
                fills.append(_scale_color(color_values[offset], color_scale))
            if _signed(x_number):
                signed += 1
            if _signed(y_number):
                signed += 1
        cache.extend(xs)
        cache.extend(ys)
        for x_number, y_number in points:
            workbook.extend((x_number, y_number))
        style = _style(item, index, option, plan['notes'])
        if no_markers:
            style = dict(style, markers=False)
        elif markers_default:
            style = dict(style, markers=True)
        built.append({'name': str(item.get('name') or sy), 'points': points, 'style': style})
        if color_values is not None:
            plan.setdefault('point_fills', []).append(fills)
    markers = any(entry['style']['markers'] for entry in built)
    chart_type = 'XY_SCATTER' if markers_default and not any(item.get('type') == 'line' for item in series) else ('XY_SCATTER_LINES' if markers else 'XY_SCATTER_LINES_NO_MARKERS')
    if markers_default and all(item.get('type') == 'scatter' for item in series):
        chart_type = 'XY_SCATTER'
    plan.update(mode='xy', chart=chart_type, series=built, missing=missing, signed=signed, cache=cache, workbook=workbook)
    if frame[x_name].dtype == pl.Datetime:
        plan['not_represented'] = list(plan['not_represented']) + ['time x is written as POSIX seconds']
    return 'native', plan


def _bubble_plan(frame, x_name, y_name, size_name, series, option, group, plan):
    parts = _partitions(frame, group)
    built = []
    missing = 0
    cache = []
    workbook = []
    for index, item in enumerate(series):
        part_index = item.get('datasetIndex', 0)
        if not isinstance(part_index, int) or part_index < 0 or part_index >= len(parts):
            part_index = 0
        part = parts[part_index]
        points = []
        xs, ys, sizes = [], [], []
        for x_value, y_value, size_value in zip(part[x_name].to_list(), part[y_name].to_list(), part[size_name].to_list()):
            x_number, y_number, size_number = _number(x_value), _number(y_value), _number(size_value)
            if x_number is None or y_number is None or size_number is None:
                missing += 1
                continue
            if size_number <= 0:
                return 'fallback', 'bubble size must be a positive supplied value'
            points.append((x_number, y_number, size_number))
            xs.append(x_number)
            ys.append(y_number)
            sizes.append(size_number)
        cache.extend(xs)
        cache.extend(ys)
        cache.extend(sizes)
        for x_number, y_number, size_number in points:
            workbook.extend((x_number, y_number, size_number))
        built.append({'name': str(item.get('name') or y_name), 'points': points, 'style': _style(item, index, option, plan['notes'])})
    plan.update(mode='bubble', chart='BUBBLE', series=built, missing=missing, cache=cache, workbook=workbook)
    plan['not_represented'] = list(plan['not_represented']) + ['bubble sizes are the supplied size column, not the on-screen pixel radius']
    return 'native', plan


def _signed(value):
    return isinstance(value, float) and value == 0.0 and math.copysign(1.0, value) < 0


def _number_text(value, *, workbook):
    if isinstance(value, bool):
        raise SlidesError('SLIDES_UNSUPPORTED', 'a boolean is not a chart value')
    number = float(value)
    if workbook and _signed(number):
        return '-0'
    return repr(number if isinstance(value, float) else number)


def _count_numbers(plan):
    exact = []
    if plan.get('mode') == 'category':
        for entry in plan['series']:
            for value in entry['values']:
                if value is not None:
                    exact.append(value)
    else:
        exact = list(plan.get('cache') or [])
    return exact


def _chart_type(name):
    from pptx.enum.chart import XL_CHART_TYPE
    return getattr(XL_CHART_TYPE, name)


def _apply_style(chart, plan):
    from pptx.dml.color import RGBColor
    from pptx.enum.chart import XL_LEGEND_POSITION, XL_MARKER_STYLE
    from pptx.util import Emu, Pt
    if plan.get('title_draw') and plan.get('title'):
        chart.has_title = True
        chart.chart_title.text_frame.text = _xml_text(str(plan['title']), plan.get('component') or 'chart', 'title')
        font = chart.chart_title.text_frame.paragraphs[0].font
        if plan.get('font_family'):
            font.name = plan['font_family'].split(',')[0].strip().strip('"')
        if plan.get('font_size'):
            font.size = Pt(float(plan['font_size']))
    else:
        chart.has_title = False
    place = plan.get('legend')
    if place is None:
        chart.has_legend = False
    else:
        chart.has_legend = True
        chart.legend.position = getattr(XL_LEGEND_POSITION, place)
        chart.legend.include_in_layout = False
    plot = chart.plots[0]
    if plan.get('gap_width') is not None and hasattr(plot, 'gap_width'):
        plot.gap_width = int(plan['gap_width'])
    show = any(entry['style'].get('labels') for entry in plan['series'])
    if show and hasattr(plot, 'has_data_labels'):
        plot.has_data_labels = True
        # The host formats showVal, and that format paints -0.0 as 0 and
        # shortens binary64. The literal string is the supplied value.
        plot.data_labels.show_value = False
        plot.data_labels.show_category_name = False
        plot.data_labels.show_series_name = False
    for index, entry in enumerate(plan['series']):
        if index >= len(plot.series):
            break
        target = plot.series[index]
        style = entry['style']
        color = style.get('color')
        # python-pptx rewrites XY_SCATTER as XY_SCATTER_LINES when the series
        # line is given a color. A marker scatter is colored on the marker.
        marker_scatter = plan['chart'] == 'XY_SCATTER'
        if color is not None and not marker_scatter:
            rgb = RGBColor(*color)
            try:
                target.format.line.color.rgb = rgb
            except (AttributeError, ValueError):
                pass
            try:
                target.format.fill.solid()
                target.format.fill.fore_color.rgb = rgb
            except (AttributeError, ValueError):
                pass
        elif color is not None:
            try:
                target.format.fill.solid()
                target.format.fill.fore_color.rgb = RGBColor(*color)
            except (AttributeError, ValueError):
                pass
        if style.get('width') is not None and not marker_scatter:
            try:
                target.format.line.width = Emu(int(round(style['width'] * 9525)))
            except (AttributeError, ValueError):
                pass
        if style.get('smooth') and hasattr(target, 'smooth'):
            target.smooth = True
        if hasattr(target, 'marker'):
            if plan['chart'] in ('LINE_MARKERS', 'LINE_MARKERS_STACKED', 'LINE_MARKERS_STACKED_100', 'RADAR_MARKERS', 'XY_SCATTER', 'XY_SCATTER_LINES') and style.get('markers'):
                target.marker.style = XL_MARKER_STYLE.CIRCLE
                if style.get('marker_size'):
                    target.marker.size = style['marker_size']
                if marker_scatter and color is not None:
                    try:
                        target.marker.format.fill.solid()
                        target.marker.format.fill.fore_color.rgb = RGBColor(*color)
                    except (AttributeError, ValueError):
                        pass
            elif hasattr(XL_MARKER_STYLE, 'NONE') and plan['chart'] in ('LINE', 'LINE_STACKED', 'LINE_STACKED_100', 'XY_SCATTER_LINES_NO_MARKERS'):
                pass
    if plan.get('point_colors'):
        palette = []
        for offset, _ in enumerate(plan['series'][0]['values']):
            palette.append(plan['series'][0]['style'].get('color'))
        colors = plan.get('_palette') or []
        series = plot.series[0]
        for offset, point in enumerate(series.points):
            color = _solid_color(colors[offset % len(colors)], plan['notes']) if colors else plan['series'][0]['style'].get('color')
            if color is None:
                continue
            point.format.fill.solid()
            point.format.fill.fore_color.rgb = RGBColor(*color)
    _axis_titles(chart, plan)
    if plan.get('hole'):
        from pptx.oxml.ns import qn
        hole = chart._element.find('.//' + qn('c:holeSize'))
        if hole is not None:
            hole.set('val', str(int(plan['hole'])))
    _force_gap(chart)
    if show:
        _exact_labels(chart, plan)


def _axis_titles(chart, plan):
    from pptx.util import Pt
    pairs = []
    try:
        pairs.append((chart.category_axis, plan.get('x_title'), plan.get('x_min'), plan.get('x_max')))
    except (ValueError, AttributeError):
        pass
    try:
        pairs.append((chart.value_axis, plan.get('y_title'), plan.get('y_min'), plan.get('y_max')))
    except (ValueError, AttributeError):
        pass
    if plan.get('mode') == 'xy':
        # Scatter charts expose the horizontal axis as the first value axis.
        try:
            axes = [plot for plot in chart.plots]
        except (ValueError, AttributeError):
            axes = []
        del axes
    for axis, title, low, high in pairs:
        if title:
            axis.has_title = True
            axis.axis_title.text_frame.text = _xml_text(str(title), plan.get('component') or 'chart', 'axis title')
            if plan.get('font_size'):
                axis.axis_title.text_frame.paragraphs[0].font.size = Pt(float(plan['font_size']))
        if low is not None and hasattr(axis, 'minimum_scale'):
            axis.minimum_scale = low
        if high is not None and hasattr(axis, 'maximum_scale'):
            axis.maximum_scale = high
        if plan.get('number_format') and hasattr(axis, 'tick_labels'):
            axis.tick_labels.number_format = plan['number_format']
            axis.tick_labels.number_format_is_linked = False


def _force_gap(chart):
    from pptx.oxml.ns import qn
    from lxml import etree
    node = chart._element.find('.//' + qn('c:dispBlanksAs'))
    if node is None:
        parent = chart._element.find('.//' + qn('c:chart'))
        node = etree.SubElement(parent, qn('c:dispBlanksAs'))
    node.set('val', 'gap')


def _label_columns(plan):
    if plan.get('mode') == 'category':
        return [list(entry.get('values') or []) for entry in plan['series']]
    columns = []
    for entry in plan['series']:
        columns.append([point[1] if len(point) > 1 else None for point in entry.get('points') or []])
    return columns


def _exact_labels(chart, plan):
    """Paint each shown data label as the supplied value's text.

    showVal stays off. A host that formats the number paints -0.0 as 0 and
    shortens a binary64 value. The literal is Python repr, the same text as
    the chart cache.
    """
    from lxml import etree
    from pptx.oxml.ns import qn
    columns = _label_columns(plan)
    series_nodes = chart._element.findall('.//' + qn('c:ser'))
    for series_node, column, entry in zip(series_nodes, columns, plan['series']):
        if not (entry.get('style') or {}).get('labels'):
            continue
        holder = series_node.find(qn('c:dLbls'))
        if holder is None:
            holder = etree.Element(qn('c:dLbls'))
            anchor = series_node.find(qn('c:cat'))
            if anchor is None:
                anchor = series_node.find(qn('c:xVal'))
            if anchor is not None:
                anchor.addprevious(holder)
            else:
                series_node.append(holder)
        for index, value in enumerate(column):
            if value is None:
                continue
            label = etree.SubElement(holder, qn('c:dLbl'))
            etree.SubElement(label, qn('c:idx')).set('val', str(index))
            tx = etree.SubElement(label, qn('c:tx'))
            rich = etree.SubElement(tx, qn('c:rich'))
            etree.SubElement(rich, qn('a:bodyPr'))
            etree.SubElement(rich, qn('a:lstStyle'))
            paragraph = etree.SubElement(rich, qn('a:p'))
            run = etree.SubElement(paragraph, qn('a:r'))
            etree.SubElement(run, qn('a:t')).text = _number_text(value, workbook=False)
            for flag in ('showLegendKey', 'showVal', 'showCatName', 'showSerName', 'showPercent'):
                etree.SubElement(label, qn('c:' + flag)).set('val', '0')
        show = holder.find(qn('c:showVal'))
        if show is None:
            show = etree.SubElement(holder, qn('c:showVal'))
        show.set('val', '0')
    for node in chart._element.findall('.//' + qn('c:dLbls')):
        if node.find(qn('c:dLbl')) is not None and any(child.tag == qn('c:dLbl') for child in node):
            continue
        show = node.find(qn('c:showVal'))
        if show is not None:
            show.set('val', '0')


def _plotted_points(plan):
    if plan.get('mode') == 'category':
        return sum(value is not None for entry in plan['series'] for value in entry['values'])
    return sum(len(entry.get('points') or []) for entry in plan['series'])


def _cache_values(plan):
    if plan.get('cache') is not None:
        return list(plan['cache'])
    values = []
    for entry in plan['series']:
        for value in entry['values']:
            if value is not None:
                values.append(value)
    return values


def _workbook_values(plan):
    if plan.get('workbook') is not None:
        return list(plan['workbook'])
    if plan.get('mode') != 'category':
        return _cache_values(plan)
    rows = list(zip(*(entry['values'] for entry in plan['series']))) if plan['series'] else []
    values = []
    for row in rows:
        for value in row:
            if value is not None:
                values.append(value)
    return values


def _rewrite_cache(chart, values):
    from pptx.oxml.ns import qn
    nodes = chart._element.findall('.//' + qn('c:numCache') + '/' + qn('c:pt') + '/' + qn('c:v'))
    if len(nodes) != len(values):
        raise SlidesError('SLIDES_UNSUPPORTED', 'chart cache has %d numeric values; the supplied series have %d' % (len(nodes), len(values)))
    for node, value in zip(nodes, values):
        node.text = _number_text(value, workbook=False)


def _rewrite_workbook(chart, values):
    workbook = chart.part.chart_workbook
    blob = workbook.xlsx_part.blob
    source = zipfile.ZipFile(BytesIO(blob))
    sheet_name = next(name for name in source.namelist() if name.startswith('xl/worksheets/sheet'))
    tree = __import__('lxml.etree', fromlist=['etree']).parse(BytesIO(source.read(sheet_name)))
    cells = []
    for cell in tree.findall('.//{%s}c' % SHEET_NS):
        kind = cell.get('t')
        if kind in ('s', 'inlineStr', 'str', 'b'):
            continue
        node = cell.find('{%s}v' % SHEET_NS)
        if node is not None and node.text not in (None, ''):
            cells.append(node)
    if len(cells) != len(values):
        raise SlidesError('SLIDES_UNSUPPORTED', 'chart workbook has %d numeric cells; the supplied series have %d' % (len(cells), len(values)))
    for node, value in zip(cells, values):
        node.text = _number_text(value, workbook=True)
    payload = BytesIO()
    with zipfile.ZipFile(payload, 'w', compression=zipfile.ZIP_DEFLATED) as target:
        for info in source.infolist():
            data = source.read(info.filename)
            if info.filename == sheet_name:
                data = __import__('lxml.etree', fromlist=['etree']).tostring(tree, xml_declaration=True, encoding='UTF-8', standalone=True)
            target.writestr(info, data)
    workbook.update_from_xlsx_blob(payload.getvalue())


def _shape_name(shape, name, descr):
    from pptx.oxml.ns import qn
    node = shape._element.find('.//' + qn('p:cNvPr'))
    node.set('name', name)
    if descr:
        node.set('descr', descr)
    return int(node.get('id'))


def _max_shape_id(slide):
    from pptx.oxml.ns import qn
    ids = [int(node.get('id')) for node in slide.shapes._spTree.iter() if node.tag == qn('p:cNvPr') and node.get('id', '').isdigit()]
    return max(ids) if ids else 0


def _add_caption(slide, text, frame, font):
    from pptx.util import Emu, Pt
    height = min(365760, frame.height // 5)
    box = slide.shapes.add_textbox(Emu(frame.left), Emu(frame.top + frame.height - height), Emu(frame.width), Emu(height))
    box.text_frame.text = text
    if font:
        box.text_frame.paragraphs[0].font.size = Pt(float(font))
    return box, height


def _group(slide, shapes, name, frame, descr):
    if len(shapes) < 2:
        return None
    from lxml import etree
    from pptx.oxml.ns import qn
    sp_tree = slide.shapes._spTree
    ident = _max_shape_id(slide) + 1
    ns_p = 'http://schemas.openxmlformats.org/presentationml/2006/main'
    ns_a = 'http://schemas.openxmlformats.org/drawingml/2006/main'
    group = etree.Element('{%s}grpSp' % ns_p)
    nv = etree.SubElement(group, '{%s}nvGrpSpPr' % ns_p)
    c_nv = etree.SubElement(nv, '{%s}cNvPr' % ns_p)
    c_nv.set('id', str(ident))
    c_nv.set('name', name)
    if descr:
        c_nv.set('descr', descr)
    etree.SubElement(nv, '{%s}cNvGrpSpPr' % ns_p)
    etree.SubElement(nv, '{%s}nvPr' % ns_p)
    props = etree.SubElement(group, '{%s}grpSpPr' % ns_p)
    xfrm = etree.SubElement(props, '{%s}xfrm' % ns_a)
    off = etree.SubElement(xfrm, '{%s}off' % ns_a)
    off.set('x', str(frame.left))
    off.set('y', str(frame.top))
    ext = etree.SubElement(xfrm, '{%s}ext' % ns_a)
    ext.set('cx', str(frame.width))
    ext.set('cy', str(frame.height))
    child_off = etree.SubElement(xfrm, '{%s}chOff' % ns_a)
    child_off.set('x', str(frame.left))
    child_off.set('y', str(frame.top))
    child_ext = etree.SubElement(xfrm, '{%s}chExt' % ns_a)
    child_ext.set('cx', str(frame.width))
    child_ext.set('cy', str(frame.height))
    for shape in shapes:
        element = shape._element
        element.getparent().remove(element)
        group.append(element)
    sp_tree.append(group)
    return ident


def _document(chart):
    from .core import dumps
    spec = chart.to_spec() if getattr(chart, 'to_spec', None) else {'family': _family_name(chart)}
    from ._data import encode_frame
    datasets = {}
    for key, frame in (getattr(chart, '_datasets', None) or {}).items():
        datasets[key] = encode_frame(frame)
    payload = {'spec': json.loads(dumps(spec)), 'datasets': datasets}
    raw = json.dumps(payload, sort_keys=True, separators=(',', ':'), ensure_ascii=False).encode('utf-8')
    return raw, hashlib.sha256(raw).hexdigest()


def _embed_sidecar(presentation, raw):
    from pptx.opc.packuri import PackURI
    from pptx.opc.package import Part
    package = presentation.part.package
    used = []
    for part in package.iter_parts():
        name = str(part.partname)
        if name.startswith('/customXml/item') and name.endswith('.xml') and 'Props' not in name:
            used.append(name)
    index = 1
    while '/customXml/item%d.xml' % index in used:
        index += 1
    item_name = '/customXml/item%d.xml' % index
    props_name = '/customXml/itemProps%d.xml' % index
    import uuid
    body = b'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n<plotengine:document contract="slides/1" xmlns:plotengine="https://github.com/AdrianAntico/PlotEngine/slides/1"><plotengine:payload>' + raw + b'</plotengine:payload></plotengine:document>'
    # The payload is JSON text. Escape it so the part stays well-formed XML.
    escaped = json.dumps(raw.decode('utf-8')).encode('utf-8')
    body = (
        b'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        b'<plotengine:document contract="slides/1.1" xmlns:plotengine="https://github.com/AdrianAntico/PlotEngine/slides/1">'
        b'<plotengine:json>' + escaped + b'</plotengine:json></plotengine:document>'
    )
    item = Part(PackURI(item_name), 'application/xml', package, body)
    props = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<ds:datastoreItem ds:itemID="{%s}" xmlns:ds="http://schemas.openxmlformats.org/officeDocument/2006/customXml"/>' % uuid.uuid4()
    ).encode('utf-8')
    props_part = Part(
        PackURI(props_name),
        'application/vnd.openxmlformats-officedocument.customXmlProperties+xml',
        package,
        props,
    )
    item.relate_to(props_part, CUSTOM_XML_PROPS_REL)
    presentation.part.relate_to(item, CUSTOM_XML_REL)
    return item_name


def SlideCapabilities(family=None, kind=None):
    """Editability of each family and kind. The planner reads the same table."""
    try:
        return _query_capabilities(family=family, kind=kind)
    except CapabilityError as error:
        message = str(error)
        detail = message.split(': ', 1)[1] if ': ' in message else message
        raise SlidesError(error.code, detail) from error


def _object(shape_id, name, kind, pptx_type, editability_class, *, series=None, points=None, reason=None, fallback_kind=None, representation=None):
    return {
        'shape_id': shape_id,
        'name': name,
        'kind': kind,
        'pptx_type': pptx_type,
        'editability': 'fallback-picture' if editability_class == 'fallback-picture' else 'native',
        'editability_class': editability_class,
        'representation': representation,
        'series': series,
        'points': points,
        'fallback_reason': reason,
        'fallback_kind': fallback_kind,
    }


def _fallback_kind_for(chart, reason):
    if isinstance(reason, str) and reason.startswith('animated or evolution'):
        return 'unsupported-by-format'
    family = 'Display' if getattr(chart, 'charts', None) else _resolve_family(chart)
    known = picture_reason(family)
    if known:
        return known[1]
    if isinstance(reason, str) and ('geographic' in reason or 'map chart' in reason):
        return 'unsupported-by-format'
    return 'necessary'


def _manifest(chart, plan, objects, editability, frame, slide_index, part, digest):
    import pptx
    from . import __version__
    exact = _count_numbers(plan) if plan and plan.get('mode') else []
    signed = sum(1 for value in exact if _signed(value))
    missing = 0 if not plan else int(plan.get('missing') or 0)
    return {
        'contract': SLIDE_CONTRACT,
        'engine': 'PlotEngine',
        'engine_version': __version__,
        'engine_commit': _engine_commit(),
        'executor': 'python',
        'python': platform.python_version(),
        'python_pptx': pptx.__version__,
        'component_id': _component_id(chart),
        'component_kind': (plan or {}).get('family') or _component_kind(chart),
        'slide_index': slide_index,
        'frame': {'left': frame.left, 'top': frame.top, 'width': frame.width, 'height': frame.height},
        'objects': objects,
        'editability': editability,
        'numeric': {
            'exact_values': len(exact),
            'signed_zero': signed,
            'missing': missing,
            'workbook_exact': any(item.get('editability_class') == 'native-chart' for item in objects),
        },
        'not_represented': [] if not plan else list(plan.get('not_represented') or []),
        'sidecar': {'part': part, 'document_sha256': digest},
        'values': 'display or exact applies to PlotEngine data labels; other engines ignore this field',
    }


def _picture(slide, path, frame, component):
    picture = Path(path)
    if not picture.is_file():
        raise SlidesError('SLIDES_PICTURE_REQUIRED', component + ': picture file is missing')
    if picture.read_bytes()[:8] != b'\x89PNG\r\n\x1a\n':
        raise SlidesError('SLIDES_PICTURE_REQUIRED', component + ': picture must be a PNG from the PlotEngine renderer')
    from pptx.util import Emu
    return slide.shapes.add_picture(str(picture), Emu(frame.left), Emu(frame.top), Emu(frame.width), Emu(frame.height))


def _write_chart(slide, chart, plan, frame):
    from pptx.chart.data import BubbleChartData, CategoryChartData, XyChartData
    from pptx.util import Emu
    if plan['mode'] == 'category':
        data = CategoryChartData()
        data.categories = plan['categories']
        for entry in plan['series']:
            data.add_series(entry['name'], tuple(entry['values']))
    elif plan['mode'] == 'bubble':
        data = BubbleChartData()
        for entry in plan['series']:
            series = data.add_series(entry['name'])
            for x_value, y_value, size in entry['points']:
                series.add_data_point(x_value, y_value, size)
    else:
        data = XyChartData()
        for entry in plan['series']:
            series = data.add_series(entry['name'])
            for x_value, y_value in entry['points']:
                series.add_data_point(x_value, y_value)
    graphic = slide.shapes.add_chart(
        _chart_type(plan['chart']),
        Emu(frame.left),
        Emu(frame.top),
        Emu(frame.width),
        Emu(frame.height),
        data,
    )
    native = graphic.chart
    plan = dict(plan)
    plan['component'] = _component_id(chart)
    plan['_palette'] = _palette(chart._option)
    _apply_style(native, plan)
    _rewrite_cache(native, _cache_values(plan))
    _rewrite_workbook(native, _workbook_values(plan))
    return graphic


def _default_frame(slide_width, slide_height):
    return PptxFrameParams(
        SLIDE_MARGIN,
        SLIDE_MARGIN,
        int(slide_width) - 2 * SLIDE_MARGIN,
        int(slide_height) - 2 * SLIDE_MARGIN,
    )


def _describe(chart, plan):
    title = plan.get('title') if plan else None
    if isinstance(title, str) and title:
        return title
    return _family_name(chart) + ' chart'


def AddToSlide(component, slide, PptxFrameParams=None, SlideExportParams=None):
    """Write one chart into an existing slide or a SlideTargetParams file.

    The slide argument is a python-pptx slide or a SlideTargetParams. The
    frame is required. The call does not add slides or change slide size.
    """
    _require_pptx()
    ident = _component_id(component) if not isinstance(component, (str, Path)) else 'component'
    frame = _params(PptxFrameParams, globals()['PptxFrameParams'], ident)
    if frame is None:
        raise SlidesError('SLIDES_FRAME', ident + ': PptxFrameParams is required')
    options = _params(SlideExportParams, globals()['SlideExportParams'], ident)
    owns_file = False
    presentation = None
    if isinstance(slide, SlideTargetParams):
        owns_file = True
        from pptx import Presentation
        target = Path(slide.path)
        if not target.is_file():
            raise SlidesError('SLIDES_TARGET', ident + ': presentation does not exist')
        presentation = Presentation(str(target))
        if slide.index >= len(presentation.slides):
            raise SlidesError('SLIDES_TARGET', ident + ': slide index is outside the presentation')
        host = presentation.slides[slide.index]
        slide_index = slide.index
    else:
        host = slide
        try:
            slide_index = list(host.part.package.presentation_part.presentation.slides).index(host)
        except (AttributeError, ValueError):
            slide_index = 0
        presentation = host.part.package.presentation_part.presentation
    if getattr(component, 'charts', None):
        decision, detail = 'fallback', _composition_reason(component)
        plan = None
    else:
        try:
            decision, detail = _plan_native(component)
        except SlidesError:
            raise
        except Exception as error:
            raise SlidesError('SLIDES_UNSUPPORTED', ident + ': ' + str(error)) from error
        plan = detail if decision == 'native' else None
    if decision != 'native':
        reason = detail
        if options.fallback == 'refuse':
            raise SlidesError('SLIDES_UNSUPPORTED', ident + ': ' + reason)
        if not options.picture:
            raise SlidesError('SLIDES_PICTURE_REQUIRED', ident + ': ' + reason)
        shape = _picture(host, options.picture, frame, ident)
        name = 'PlotEngine:' + ident + ':picture'
        descr = options.alt_text or _describe(component, None)
        shape_id = _shape_name(shape, name, _xml_text(descr, ident, 'alt_text'))
        kind_name = _fallback_kind_for(component, reason)
        objects = [_object(
            shape_id, name, 'picture', None, 'fallback-picture',
            reason=reason, fallback_kind=kind_name, representation='picture',
        )]
        editability = 'fallback-picture'
        plan = {'mode': None, 'not_represented': list(_INTERACTIVE), 'missing': 0, 'series': [], 'family': _resolve_family(component) if not getattr(component, 'charts', None) else _component_kind(component)}
    elif plan.get('mode') == 'shapes':
        ident = _component_id(component)
        drawn = draw_shapes(host, plan, frame, ident, values=options.values)
        if not drawn:
            raise SlidesError('SLIDES_UNSUPPORTED', ident + ': shape plan produced no objects')
        descr = options.alt_text or (plan.get('title') if options.title and plan.get('title') else _describe(component, plan))
        descr = _xml_text(str(descr), ident, 'alt_text')
        objects = []
        for shape in drawn:
            node = shape._element.find('.//{http://schemas.openxmlformats.org/presentationml/2006/main}cNvPr')
            kind_name = 'table' if node is not None and str(node.get('name', '')).endswith(':table') else 'shape'
            objects.append(_object(
                int(node.get('id')), node.get('name'), kind_name, None, 'editable-shapes',
                representation=plan.get('representation'),
            ))
        if len(drawn) > 1:
            group_id = _group(host, drawn, 'PlotEngine:' + ident + ':component', frame, descr)
            objects.insert(0, _object(group_id, 'PlotEngine:' + ident + ':component', 'group', None, 'editable-shapes', representation=plan.get('representation')))
        editability = 'native'
    else:
        ident = _component_id(component)
        chart_frame = frame
        shapes = []
        caption_height = 0
        if options.caption and plan.get('caption'):
            caption_height = min(365760, frame.height // 5)
            chart_frame = PptxFrameParams(frame.left, frame.top, frame.width, frame.height - caption_height)
        if not _cache_values(plan) and plan.get('mode') != 'category':
            raise SlidesError('SLIDES_UNSUPPORTED', ident + ': chart has no finite supplied values')
        if plan.get('mode') == 'category' and not any(value is not None for entry in plan['series'] for value in entry['values']):
            raise SlidesError('SLIDES_UNSUPPORTED', ident + ': chart has no finite supplied values')
        plan = dict(plan, title_draw=options.title, values=options.values, component=ident)
        if plan.get('mode') == 'chartex':
            from .slide_chartex import add_chartex
            shape_id = add_chartex(host, plan, chart_frame, component)
            descr = options.alt_text or (plan.get('title') if options.title and plan.get('title') else _describe(component, plan))
            objects = [_object(
                shape_id, 'PlotEngine:' + ident + ':chart', 'chart', 'chartEx', 'native-chart',
                series=1, points=len(plan.get('chartex_values') or []),
                representation=plan.get('representation'),
            )]
            editability = 'native'
            raw, digest = _document(component) if getattr(component, 'to_spec', None) else (b'{}', hashlib.sha256(b'{}').hexdigest())
            part = _embed_sidecar(presentation, raw) if options.sidecar else None
            manifest = _manifest(component, plan, objects, editability, frame, slide_index, part, digest)
            if owns_file:
                _atomic_save(presentation, Path(slide.path))
            return manifest
        graphic = _write_chart(host, component, plan, chart_frame)
        patch_chart(graphic.chart, plan)
        shapes.append(graphic)
        if options.caption and plan.get('caption'):
            box, _ = _add_caption(host, _xml_text(str(plan['caption']), ident, 'caption'), frame, plan.get('font_size'))
            shapes.append(box)
        descr = options.alt_text or (plan.get('title') if options.title and plan.get('title') else _describe(component, plan))
        descr = _xml_text(str(descr), ident, 'alt_text')
        name = 'PlotEngine:' + ident + ':chart'
        shape_id = _shape_name(graphic, name, descr)
        chart_class = plan.get('editability_class') or 'native-chart'
        objects = [_object(
            shape_id, name, 'chart', plan.get('pptx_type') or plan['chart'], chart_class,
            series=len(plan['series']), points=_plotted_points(plan),
            representation=plan.get('representation') or representation_for(plan.get('family'), plan.get('kind_name')),
        )]
        if len(shapes) > 1:
            _shape_name(shapes[1], 'PlotEngine:' + ident + ':caption', descr)
            objects.append(_object(
                int(shapes[1]._element.find('.//{http://schemas.openxmlformats.org/presentationml/2006/main}cNvPr').get('id')),
                'PlotEngine:' + ident + ':caption', 'text', None, 'editable-shapes',
                representation='text box',
            ))
            group_id = _group(host, shapes, 'PlotEngine:' + ident + ':component', frame, descr)
            objects.insert(0, _object(group_id, 'PlotEngine:' + ident + ':component', 'group', None, 'editable-shapes', representation='group'))
        editability = 'native'
    raw, digest = _document(component) if getattr(component, 'to_spec', None) else (b'{}', hashlib.sha256(b'{}').hexdigest())
    part = _embed_sidecar(presentation, raw) if options.sidecar else None
    manifest = _manifest(component, plan, objects, editability, frame, slide_index, part, digest)
    if owns_file:
        _atomic_save(presentation, Path(slide.path))
    return manifest


def _atomic_save(presentation, path: Path):
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=path.parent, suffix='.pptx.tmp')
    os.close(fd)
    try:
        presentation.save(tmp)
        os.replace(tmp, path)
    finally:
        if Path(tmp).exists():
            Path(tmp).unlink()


def export_pptx(chart, path, *, overwrite=False, frame=None, options=None):
    """Write a one-slide 16:9 deck and a sibling slides/1.1 manifest."""
    _require_pptx()
    from pptx import Presentation
    path = Path(path)
    sidecar = path.with_name(path.stem + '.slides.json')
    if not overwrite and (path.exists() or sidecar.exists()):
        raise FileExistsError(path if path.exists() else sidecar)
    presentation = Presentation()
    presentation.slide_width = SLIDE_WIDTH
    presentation.slide_height = SLIDE_HEIGHT
    layout = presentation.slide_layouts[6]
    slide = presentation.slides.add_slide(layout)
    for shape in list(slide.shapes):
        if getattr(shape, 'is_placeholder', False):
            shape._element.getparent().remove(shape._element)
    chosen = frame or _default_frame(SLIDE_WIDTH, SLIDE_HEIGHT)
    # AddToSlide would save when given SlideTargetParams. Pass the live slide
    # and save once so the manifest sidecar is written beside the deck.
    manifest = AddToSlide(chart, slide, PptxFrameParams=chosen, SlideExportParams=options)
    _atomic_save(presentation, path)
    text = json.dumps(manifest, indent=2, sort_keys=True) + '\n'
    fd, tmp = tempfile.mkstemp(dir=path.parent, suffix='.json.tmp')
    os.close(fd)
    try:
        Path(tmp).write_text(text, encoding='utf-8')
        os.replace(tmp, sidecar)
    finally:
        if Path(tmp).exists():
            Path(tmp).unlink()
    return manifest


def _load_component(path: Path):
    if zipfile.is_zipfile(path):
        from .lifecycle import Open
        return Open(path)
    try:
        payload = json.loads(path.read_text(encoding="utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError) as exc:
        raise SlidesError("SLIDES_TARGET", "Open RDS files in R with Open() before slide export. Supply a PlotEngine archive or slides component.") from exc
    if not isinstance(payload, dict) or payload.get('contract') != 'plotengine.slides.component':
        raise SlidesError('SLIDES_TARGET', 'component file is not a PlotEngine archive or slides component')
    return _component_from_json(payload)


def _component_from_json(payload):
    """Rebuild a chart from the R bridge's column document."""
    import plotengine as pe
    if payload.get("family") == "NativeChart":
        from .core import Chart
        option = payload.get("option")
        if not isinstance(option, dict):
            raise SlidesError("SLIDES_TARGET", "NativeChart needs a chart option object.")
        return Chart(option)
    columns = payload.get("columns") or {}
    data = {}
    for name, column in columns.items():
        kind = column.get('type')
        values = []
        for item in column.get('values') or []:
            if item is None:
                values.append(None)
            elif kind == 'float':
                values.append(float.fromhex(item) if isinstance(item, str) and item.startswith(('0x', '-0x')) else float(item))
            elif kind == 'int':
                values.append(int(item))
            else:
                values.append(item)
        data[name] = values
    frame = pl.DataFrame(data)
    family = payload.get('family')
    roles = payload.get('roles') or {}
    constructor = getattr(pe, family)
    kwargs = {key: value for key, value in roles.items() if value is not None}
    for key in ('stacked', 'hole', 'kind', 'smooth'):
        if key in (payload.get('args') or {}):
            kwargs[key] = payload['args'][key]
    try:
        chart = constructor(frame, **kwargs)
    except TypeError:
        chart = constructor(data=frame, **kwargs)
    if payload.get('id'):
        chart._metadata = dict(chart._metadata or {})
        chart._metadata['id'] = payload['id']
    flags = payload.get('option_flags') or {}
    if not isinstance(flags, dict):
        flags = {}
    series = chart._option.get('series') or []
    if isinstance(series, dict):
        series = [series]
    if flags.get('step') not in (None, False):
        for item in series:
            if isinstance(item, dict):
                item['step'] = flags['step']
        if chart._recipe is not None:
            chart._recipe.setdefault('args', {})['step'] = flags['step']
    if flags.get('secondary_axis'):
        for item in series:
            if isinstance(item, dict):
                item['yAxisIndex'] = 1
    for mark in flags.get('marks') or []:
        for item in series:
            if isinstance(item, dict):
                item[mark] = {'data': []}
    if flags.get('rose') not in (None, False):
        for item in series:
            if isinstance(item, dict):
                item['roseType'] = flags['rose']
        if chart._recipe is not None:
            chart._recipe.setdefault('args', {})['rose'] = flags['rose']
    return chart


def _argument_text(text):
    if text is None:
        return None
    if isinstance(text, str) and text.startswith('@'):
        return Path(text[1:]).read_text(encoding='utf-8')
    return text


def _parse_frame(text):
    text = _argument_text(text)
    if not text:
        return None
    payload = json.loads(text)
    if not isinstance(payload, dict):
        raise SlidesError('SLIDES_FRAME', 'frame JSON must be an object of EMU integers')
    allowed = {'left', 'top', 'width', 'height'}
    if set(payload) - allowed:
        raise SlidesError('SLIDES_FRAME', 'unknown frame fields: ' + ', '.join(sorted(set(payload) - allowed)))
    return PptxFrameParams(**payload)


def _parse_options(text):
    text = _argument_text(text)
    if not text:
        return SlideExportParams()
    payload = json.loads(text)
    if not isinstance(payload, dict):
        raise SlidesError('SLIDES_UNSUPPORTED', 'options JSON must be an object')
    allowed = {'fallback', 'picture', 'title', 'caption', 'alt_text', 'values', 'sidecar'}
    unknown = set(payload) - allowed
    if unknown:
        raise SlidesError('SLIDES_UNSUPPORTED', 'unknown SlideExportParams fields: ' + ', '.join(sorted(unknown)))
    return SlideExportParams(**payload)


def main(argv=None):
    parser = argparse.ArgumentParser(prog='python -m plotengine.slides')
    parser.add_argument('command', choices=('add', 'export', 'capabilities'))
    parser.add_argument('--component', default=None)
    parser.add_argument('--target', default=None)
    parser.add_argument('--index', type=int, default=0)
    parser.add_argument('--frame', default=None)
    parser.add_argument('--options', default=None)
    parser.add_argument('--family', default=None)
    parser.add_argument('--kind', default=None)
    parser.add_argument('--overwrite', action='store_true')
    args = parser.parse_args(argv)
    try:
        if args.command == 'capabilities':
            rows = SlideCapabilities(family=args.family, kind=args.kind)
            json.dump(rows, sys.stdout, indent=2, sort_keys=True)
            sys.stdout.write('\n')
            return 0
        if not args.component or not args.target:
            print('SLIDES_TARGET: component and target are required', file=sys.stderr)
            return 1
        chart = _load_component(Path(args.component))
        frame = _parse_frame(args.frame)
        options = _parse_options(args.options)
        if args.command == 'add':
            manifest = AddToSlide(chart, SlideTargetParams(args.target, args.index), PptxFrameParams=frame, SlideExportParams=options)
        else:
            manifest = export_pptx(chart, args.target, overwrite=args.overwrite, frame=frame, options=options)
    except SlidesError as error:
        print(str(error), file=sys.stderr)
        return 1
    except FileExistsError as error:
        print('SLIDES_TARGET: file exists: ' + str(error), file=sys.stderr)
        return 1
    json.dump(manifest, sys.stdout, indent=2, sort_keys=True)
    sys.stdout.write('\n')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
