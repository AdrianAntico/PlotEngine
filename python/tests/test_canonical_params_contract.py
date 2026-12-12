"""Permanent canonical Params contract.

Nested typed parameters are named exactly like the constructors they accept.
Known semantic children are not hidden in ComponentsParams. These checks cover
signatures, native options, and the public example surface. Browser painting
is qualified separately.
"""
import importlib.util
import inspect
import re
import struct
from pathlib import Path

import pytest
import polars as pl
import plotengine as pe

ROOT = Path(__file__).resolve().parents[2]
ROLES = [
    'XAxisParams', 'YAxisParams', 'AngleAxisParams', 'RadiusAxisParams',
    'SingleAxisParams', 'ParallelAxisParams', 'XAxis3DParams', 'YAxis3DParams', 'ZAxis3DParams',
]
FORBIDDEN = (
    re.compile(r'AxisParams\s*\(\s*(?:pe\.)?(?:XAxisParams|YAxisParams|AngleAxisParams|RadiusAxisParams|SingleAxisParams|ParallelAxisParams|XAxis3DParams|YAxis3DParams|ZAxis3DParams)\s*='),
    re.compile(r'DataZoomParams\s*\(\s*inside\s*='),
    re.compile(r'DataZoomParams\s*\(\s*slider\s*='),
    re.compile(r'ComponentsParams\s*\(\s*(?:pe\.)?AxisParams\s*\('),
    re.compile(r'\b(?:pe\.)?(?:GroupedBars|StackedBars|StackedAreas|StepLines|SmoothLines)\s*\('),
)


def sales():
    return pl.DataFrame({'month': ['Jan', 'Feb', 'Mar'], 'amount': [10.0, 1.0000000000000002, -0.0]})


def acceptance(**extra):
    values = dict(
        data=sales(),
        x='month',
        y='amount',
        TitleParams=pe.TitleParams(text='Counter takings'),
        LabelParams=pe.LabelParams(show=True, color='#ff0033'),
        AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
        DataZoomParams=pe.DataZoomParams(
            InsideZoomParams=pe.InsideZoomParams(filterMode='none'),
            SliderZoomParams=pe.SliderZoomParams(filterMode='none', bottom=38),
        ),
    )
    values.update(extra)
    return values


def component(option, key):
    value = option[key]
    if isinstance(value, list):
        assert len(value) == 1
        return value[0]
    return value


def test_axis_and_zoom_signatures_name_their_constructors():
    axis = inspect.signature(pe.AxisParams)
    params = list(axis.parameters)
    assert params[:5] == ['axis', 'index', 'name', 'position', 'nameGap']
    assert not any(name in params for name in ROLES)
    assert all(hasattr(pe, name) for name in ROLES)
    assert all(p.kind is inspect.Parameter.KEYWORD_ONLY for p in axis.parameters.values())
    lines = inspect.signature(pe.Lines)
    assert 'XAxisParams' in lines.parameters and 'YAxisParams' in lines.parameters
    assert 'stacked' in inspect.signature(pe.Bars).parameters
    assert 'stacked' in inspect.signature(pe.Areas).parameters
    assert 'step' in lines.parameters and 'smooth' in lines.parameters
    for name in ('GroupedBars', 'StackedBars', 'StackedAreas', 'StepLines', 'SmoothLines'):
        assert not hasattr(pe, name)
    zoom = inspect.signature(pe.DataZoomParams)
    assert list(zoom.parameters)[:3] == ['InsideZoomParams', 'SliderZoomParams', 'ComponentsParams']
    assert 'inside' not in zoom.parameters and 'slider' not in zoom.parameters
    assert 'AxisParams' not in inspect.signature(pe.AxisPointerParams).parameters
    assert 'axis' in inspect.signature(pe.AxisPointerParams).parameters
    assert 'index' in inspect.signature(pe.XAxisParams).parameters
    assert 'index' in inspect.signature(pe.YAxisParams).parameters
    native = pe.XAxisParams(name='Month', index=0).native()
    assert native['name'] == 'Month' and 'index' not in native
    assert list(inspect.signature(pe.TitleParams).parameters)[:3] == ['show', 'text', 'subtext']
    assert list(inspect.signature(pe.LegendParams).parameters)[0] == 'show'
    assert 'title' not in lines.parameters
    for name in ('Network', 'Transitions', 'Update'):
        assert 'layout' in inspect.signature(getattr(pe, name)).parameters
    y_axis = list(inspect.signature(pe.YAxisParams).parameters)
    assert y_axis[0] == 'show' and 'index' in y_axis and y_axis.index('show') < y_axis.index('index')


def test_acceptance_example_resolves_named_children():
    for family in (pe.Areas, pe.Lines):
        chart = family(**acceptance())
        option = pe.PlotOption(chart)
        assert component(option, 'xAxis')['name'] == 'Month'
        assert component(option, 'yAxis')['name'] == 'Takings'
        assert option['title']['text'] == 'Counter takings'
        zooms = option['dataZoom']
        assert [z['type'] for z in zooms] == ['inside', 'slider']
        assert all(z['filterMode'] == 'none' for z in zooms)
        assert zooms[1]['bottom'] == 38
        series = option['series'][0]
        assert series['type'] == 'line'
        assert series['label']['show'] is True
        assert series['label']['color'] == '#ff0033'
        assert series['label']['position'] == 'top'
        assert series['showSymbol'] is True
        assert series['symbolSize'] == 0
        packed = [struct.pack('>d', v) for v in option['dataset'][0]['source']['amount']]
        assert packed == [struct.pack('>d', v) for v in sales()['amount']]


def test_obsolete_axis_and_zoom_pathways_are_rejected():
    assert pe.AxisParams(axis='y', name='Takings').native()['yAxis']['name'] == 'Takings'
    with pytest.raises(TypeError):
        pe.AxisParams(XAxisParams=pe.XAxisParams(name='Month'))
    with pytest.raises(TypeError):
        pe.DataZoomParams(inside=pe.InsideZoomParams())
    with pytest.raises(TypeError):
        pe.DataZoomParams(slider=pe.SliderZoomParams())
    with pytest.raises(TypeError):
        pe.DataZoomParams(InsideZoomParams=pe.SliderZoomParams())
    with pytest.raises(TypeError):
        pe.Lines(**acceptance(AxisParams=pe.ComponentsParams(
            pe.AxisParams(axis='x', name='Month'),
            pe.AxisParams(axis='y', name='Takings'),
        )))
    with pytest.raises(ValueError):
        pe.Lines(**acceptance(AxisParams=None))


def test_repeated_role_axes_keep_order_and_refuse_duplicates():
    frame = pl.DataFrame({'month': ['Jan', 'Feb'], 'actual': [1.0, 2.0], 'plan': [3.0, 4.0]})
    chart = pe.Lines(
        data=frame, x='month', y=['actual', 'plan'], y_axis=[0, 1],
        AxisParams=pe.AxisParams(axis=['y', 'y'], name=['Actual', 'Plan']),
    )
    assert [axis['name'] for axis in pe.PlotOption(chart)['yAxis']] == ['Actual', 'Plan']
    with pytest.raises(ValueError, match='duplicate'):
        pe.Lines(
            data=frame, x='month', y=['actual', 'plan'], y_axis=[0, 1],
            AxisParams=pe.AxisParams(
                axis=['y', 'y'],
                index=[0, 0],
                name=['Actual', 'Plan'],
            ),
        )
    with pytest.raises(TypeError):
        pe.Update(chart, AxisParams=pe.AxisParams(YAxisParams=pe.ComponentsParams()))


def test_explicit_line_labels_anchor_without_flipping_unlabeled_lines():
    plain = pe.Lines(data=sales(), x='month', y='amount')
    unmarked = pe.PlotOption(plain)['series'][0]
    assert unmarked.get('label', {}).get('show') is not True
    assert unmarked.get('showSymbol') is not True
    assert unmarked.get('symbolSize') != 0
    hidden = pe.Lines(
        data=sales(), x='month', y='amount',
        LabelParams=pe.LabelParams(show=True),
        SeriesParams=pe.SeriesParams(showSymbol=False),
    )
    anchored = pe.PlotOption(hidden)['series'][0]
    assert anchored['showSymbol'] is True and anchored['symbolSize'] == 0
    marked = pe.Lines(
        data=sales(), x='month', y='amount',
        LabelParams=pe.LabelParams(show=True),
        SeriesParams=pe.SeriesParams(showSymbol=True, symbolSize=9),
    )
    visible = pe.PlotOption(marked)['series'][0]
    assert visible['showSymbol'] is True and visible['symbolSize'] == 9
    bars = pe.Bars(data=sales(), x='month', y='amount', LabelParams=pe.LabelParams(show=True))
    assert pe.PlotOption(bars)['series'][0].get('symbolSize') != 0


def test_group_headers_do_not_rewrite_authored_titles():
    frame = pl.DataFrame({'month': ['Jan', 'Feb', 'Jan', 'Feb'], 'amount': [1.0, 2.0, 3.0, 4.0], 'shop': ['North', 'North', 'East', 'East']})
    board = pe.Areas(
        data=frame, x='month', y='amount', group='shop',
        TitleParams=pe.TitleParams(text='Counter takings'),
        DisplayParams=pe.DisplayParams(type='grid'),
    )
    assert [pe.PlotOption(chart)['title']['text'] for chart in board.charts] == ['Counter takings', 'Counter takings']
    html = board.to_html()
    assert len(re.findall(r'<h3 class="vi-partition-header"[^>]*>North</h3>', html)) == 1
    assert len(re.findall(r'<h3 class="vi-partition-header"[^>]*>East</h3>', html)) == 1
    titles = [pe.PlotOption(chart)['title']['text'] for chart in board.charts]
    assert titles == ['Counter takings', 'Counter takings']
    assert all('?' not in title for title in titles)


def test_public_surface_rejects_obsolete_configuration_spellings():
    roots = [ROOT / 'README.md', ROOT / 'inst' / 'examples', ROOT / 'man', ROOT / 'docs-site/source/docs', ROOT / 'python' / 'src', ROOT / 'R']
    hits = []
    for base in roots:
        files = [base] if base.is_file() else base.rglob('*')
        for path in files:
            if not path.is_file() or path.suffix.lower() not in {'.py', '.r', '.rd', '.md', ''}:
                continue
            if path.suffix == '' and path.name != 'README.md':
                continue
            text = path.read_text(encoding='utf-8')
            for pattern in FORBIDDEN:
                if pattern.search(text):
                    hits.append(str(path.relative_to(ROOT)) + ' ' + pattern.pattern)
    assert hits == []
    readme = (ROOT / 'README.md').read_text(encoding='utf-8')
    assert '\ufffd' not in readme and ' ? ' not in readme
    spec = importlib.util.spec_from_file_location('audit_params_surface', ROOT / 'dev/tools' / 'audit_params_surface.py')
    audit = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(audit)
    record = audit.check(ROOT, write=False)
    assert record['errors'] == []
    assert record['constructors'] >= 238
