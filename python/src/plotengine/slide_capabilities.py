"""Authoritative slide editability for every PlotEngine family.

``SlideCapabilities`` and the slide planner both read ``RECORDS``. A picture
is never described as editable, and a shape group is never described as a chart.
"""
from __future__ import annotations

TABLE_AXIS_LIMIT = 40
TABLE_CELL_LIMIT = 1600
GRID_CELL_LIMIT = 2500

_CHART_CONDITIONS = (
    'animated or evolution frames',
    'JS callback formatters other than a tooltip',
    'markArea',
    'markPoint',
    'non-constant markLine',
    'secondary y-axis',
)

_SHAPE_CONDITIONS = (
    'animated or evolution frames',
    'JS callback formatters are not evaluated',
)


def _row(family, kind, editability_class, representation, reason, fallback_kind=None, conditions=()):
    return {
        'family': family,
        'kind': kind,
        'editability_class': editability_class,
        'representation': representation,
        'fallback_kind': fallback_kind,
        'reason': reason,
        'conditions': list(conditions),
    }


def _native(family, kind, representation, reason, conditions=_CHART_CONDITIONS):
    return _row(family, kind, 'native-chart', representation, reason, None, conditions)


def _shapes(family, kind, representation, reason, conditions=_SHAPE_CONDITIONS):
    return _row(family, kind, 'editable-shapes', representation, reason, None, conditions)


def _picture(family, kind, reason, fallback_kind, representation='picture'):
    return _row(family, kind, 'fallback-picture', representation, reason, fallback_kind, ())


_HEAT_CONDITIONS = (
    'animated or evolution frames',
    'more than %d cells is a picture' % GRID_CELL_LIMIT,
    'more than %d cells, or an axis longer than %d, is a rectangle grid rather than a table' % (TABLE_CELL_LIMIT, TABLE_AXIS_LIMIT),
    'duplicate cells that disagree are not averaged',
)

RECORDS = (
    _native('Lines', None, 'PowerPoint line chart, or XY scatter-with-lines',
            'category and date lines are category charts; numeric and time lines are XY scatter-with-lines',
            _CHART_CONDITIONS + ('category step lines', 'bar and area on one axis')),
    _native('Areas', None, 'PowerPoint area chart', 'stacked and 100% area use the matching PowerPoint grouping',
            _CHART_CONDITIONS + ('category step lines',)),
    _native('Bars', None, 'PowerPoint column or bar chart', 'clustered, stacked, and 100% column or bar charts',
            _CHART_CONDITIONS + ('bar and area on one axis',)),
    _native('Points', None, 'PowerPoint XY scatter or bubble chart',
            'a size column is a bubble chart; a retained colour column is per-point fill',
            _CHART_CONDITIONS + ('categorical x', 'colour scale with no retained colour column')),
    _native('Histogram', None, 'PowerPoint column chart with no gap',
            'bins are categories of the form [lower, upper), not a numeric axis'),
    _native('Distribution', 'density', 'XY scatter-with-lines', 'supplied density coordinates, not an estimated density'),
    _native('Distribution', 'histogram', 'PowerPoint column chart with no gap', 'supplied histogram heights stay category columns'),
    _native('Distribution', 'qq', 'PowerPoint XY scatter', 'supplied quantile-quantile pairs'),
    _picture('Distribution', 'ridge', 'ridge distribution has no native PowerPoint chart equivalent', 'necessary'),
    _picture('Distribution', 'violin', 'violin distribution has no native PowerPoint chart equivalent', 'necessary'),
    _native('Pie', None, 'PowerPoint pie or doughnut chart', 'a hole greater than 0 is a doughnut; rose wedges are a separate kind',
            _CHART_CONDITIONS + ('rose=TRUE is editable shapes, not a doughnut',)),
    _shapes('Pie', 'rose', 'preset PIE autoshapes, or BLOCK_ARC when a hole is set',
            'angle follows the supplied share; radius follows roseType radius or area'),
    _native('Radar', None, 'PowerPoint radar chart', 'indicator bounds are not separate PowerPoint axes'),
    _native('Diagnostics', 'residuals', 'XY scatter plus a dashed reference series',
            'the residual origin is a 2-point series named reference:origin'),
    _native('Diagnostics', 'calibration', 'XY scatter-with-lines', 'supplied calibration coordinates'),
    _native('Diagnostics', 'roc', 'XY scatter-with-lines', 'supplied ROC coordinates; no area is invented'),
    _native('LineLayer', None, 'PowerPoint line chart', 'the same chart as Lines when it is not mixed with bars',
            _CHART_CONDITIONS + ('bar and line on one axis is one combo chart', 'category step lines')),
    _native('AreaLayer', None, 'PowerPoint area chart', 'the same chart as Areas'),
    _native('BarLayer', None, 'PowerPoint column or bar chart', 'the same chart as Bars',
            _CHART_CONDITIONS + ('bar and line on one axis is one combo chart',)),
    _native('ScatterLayer', None, 'PowerPoint XY scatter', 'the same chart as Points'),
    _native('Candles', None, 'PowerPoint stock chart (OHLC)',
            'a line chart is rewritten as c:stockChart with high-low lines and up-down bars',
            _CHART_CONDITIONS + ('volume or a second plot is a picture',)),
    _native('CandlestickLayer', None, 'PowerPoint stock chart (OHLC)',
            'a chart whose series are candlesticks uses the Candles stock chart',
            _CHART_CONDITIONS + ('volume or a second plot is a picture', 'mixed with other series')),
    _shapes('Forest', None, 'estimate marker, interval line, and a reference line',
            'custom error bars did not survive a LibreOffice 24.2 or 25.2 save, so the supplied estimate, lower, and upper stay on the shape'),
    _native('EffectScatter', None, 'PowerPoint XY scatter', 'the ripple is animation and is not represented'),
    _native('EffectScatterLayer', None, 'PowerPoint XY scatter', 'the ripple is animation and is not represented'),
    _shapes('Boxes', None, 'IQR rectangle, median, whiskers, caps, outlier ovals, and a value axis',
            'the supplied five-number summary is the shape name, alt text, and sidecar; editing a shape does not recompute it'),
    _shapes('BoxplotLayer', None, 'IQR rectangle, median, whiskers, caps, and outlier ovals',
            'the same shapes as Boxes when the series are box plots'),
    _shapes('Heatmap', None, 'native table, cell fill = colour scale',
            'cell text is the supplied value; missing cells are empty', _HEAT_CONDITIONS),
    _shapes('MatrixHeatmap', None, 'native table, cell fill = colour scale',
            'cell text is the supplied value; missing cells are empty', _HEAT_CONDITIONS),
    _shapes('Calendar', None, 'native table of weeks by weekday, cell fill = colour scale',
            'days absent from the data stay empty, not zero', _HEAT_CONDITIONS),
    _shapes('Funnel', None, 'one trapezoid per stage',
            'width follows the supplied value, sort, and funnel alignment; no conversion rate is computed'),
    _native('Points', 'combo', 'column or bar chart plus a line chart in the same plot area',
            'bar and line series that share one value axis',
            ('secondary y-axis', 'bar and area together')),
    _shapes('PolarBars', None, 'BLOCK_ARC autoshapes',
            'each bar is centered on the supplied angle; the angular width is 80% of the minimum gap, or 12 degrees for one angle',
            _SHAPE_CONDITIONS + ('negative radius',)),
    _shapes('PolarLines', None, 'freeform polyline at polar positions',
            'angle 0 is the top and angles increase clockwise, matching the ECharts angle axis'),
    _shapes('PolarScatter', None, 'ovals at polar positions',
            'angle 0 is the top and angles increase clockwise; marker diameter is the series symbol size'),
    _shapes('Parallel', None, 'one freeform polyline per row and one axis per variable',
            'each variable keeps its own scale; a shared scale would be misleading'),
    _shapes('Ternary', None, 'triangle frame and ovals at the engine projection',
            'the projection x=b+c/2, y=sqrt(3)*c/2 is the one Ternary already stores; original components stay on the shape'),
    _shapes('Vectors', None, 'straight arrow connectors inside an axis frame',
            'each connector uses the supplied origin and endpoint'),
    _shapes('Gauge', None, 'BLOCK_ARC track, value arc, needle, and value text',
            'one supplied indicator inside the supplied bounds; several rows are a Display composition'),
    _picture('Sankey', None, 'layout is computed by ECharts at render time; sankey flows have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Treemap', None, 'layout is computed by ECharts at render time; treemaps have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Sunburst', None, 'layout is computed by ECharts at render time; sunburst charts have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Tree', None, 'layout is computed by ECharts at render time; tree diagrams have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Network', None, 'layout is computed by ECharts at render time; network graphs have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Chord', None, 'chord diagrams have no native PowerPoint chart equivalent', 'necessary'),
    _picture('ThemeRiver', None, 'theme-river charts have no native PowerPoint chart equivalent', 'necessary'),
    _picture('PictorialBar', None, 'pictorial bars have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Scene', None, 'process scenes have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Transitions', None, 'transition diagrams have no native PowerPoint chart equivalent', 'necessary'),
    _picture('SurfaceViews', None, '3D surface views have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Surface3D', None, '3D / ECharts-GL charts have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Points3D', None, '3D / ECharts-GL charts have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Path3D', None, '3D / ECharts-GL charts have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Vectors3D', None, '3D / ECharts-GL charts have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Bar3D', None, '3D / ECharts-GL charts have no native PowerPoint chart equivalent', 'necessary'),
    _picture('FlowGL', None, '3D / ECharts-GL charts have no native PowerPoint chart equivalent', 'necessary'),
    _picture('Choropleth', None, 'geographic and map charts have no native PowerPoint chart equivalent', 'unsupported-by-format'),
    _picture('GeoPoints', None, 'geographic and map charts have no native PowerPoint chart equivalent', 'unsupported-by-format'),
    _picture('GeoRoutes', None, 'geographic and map charts have no native PowerPoint chart equivalent', 'unsupported-by-format'),
    _picture('GeoBubbles', None, 'geographic and map charts have no native PowerPoint chart equivalent', 'unsupported-by-format'),
    _picture('Display', None, 'a composition is not one native chart', 'necessary', 'picture'),
    _native('PlotOption', None, 'the native chart matching the resolved series, or a picture',
            'a raw option is a native chart when its series match a supported chart; otherwise it is a picture',
            _CHART_CONDITIONS + ('series with no supported chart',)),
)

_BY_FAMILY = {}
for _record in RECORDS:
    _BY_FAMILY.setdefault(_record['family'], []).append(_record)

_PICTURES = {
    record['family']: record
    for record in RECORDS
    if record['editability_class'] == 'fallback-picture' and record['kind'] is None
}


class CapabilityError(Exception):
    def __init__(self, code, message):
        self.code = code
        super().__init__(code + ': ' + message)


def _check_name(value, label):
    if value is None:
        return
    if not isinstance(value, str) or not value:
        raise CapabilityError('SLIDES_UNSUPPORTED', 'SlideCapabilities ' + label + ' requires a name')


def SlideCapabilities(family=None, kind=None):
    """One record per family, and per kind where kinds differ.

    ``family`` and ``kind`` are optional names. There is no configuration
    object. The records are the same list the slide planner reads.
    """
    _check_name(family, 'family')
    _check_name(kind, 'kind')
    rows = list(RECORDS)
    if family is not None:
        rows = [row for row in rows if row['family'] == family]
        if not rows:
            raise CapabilityError(
                'SLIDES_UNSUPPORTED',
                'SlideCapabilities family is not a PlotEngine family, layer, Display, or PlotOption',
            )
    if kind is not None:
        rows = [row for row in rows if row['kind'] == kind]
        if not rows:
            raise CapabilityError('SLIDES_UNSUPPORTED', 'SlideCapabilities kind is not a ' + (family or 'known') + ' kind')
    return [dict(row, conditions=list(row['conditions'])) for row in rows]


def picture_reason(family, kind=None):
    rows = _BY_FAMILY.get(family) or []
    if kind is not None:
        for row in rows:
            if row['kind'] == kind and row['editability_class'] == 'fallback-picture':
                return row['reason'], row['fallback_kind']
    for row in rows:
        if row['kind'] is None and row['editability_class'] == 'fallback-picture':
            return row['reason'], row['fallback_kind']
    return None


def representation_for(family, kind=None):
    rows = _BY_FAMILY.get(family) or []
    if kind is not None:
        for row in rows:
            if row['kind'] == kind:
                return row['representation']
    for row in rows:
        if row['kind'] is None:
            return row['representation']
    if rows:
        return rows[0]['representation']
    return None
