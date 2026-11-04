"""Supplied distribution geometry keeps its values and gains a distinct presentation."""
# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Boxes as _engine_Boxes
from plotengine.advanced import Diagnostics as _engine_Diagnostics
from plotengine.advanced import Distribution as _engine_Distribution
from plotengine.core import open_chart as _engine_open_chart
import polars as pl
import pytest


THEMES = ['studio', 'nocturne', 'editorial', 'aurora', 'copper', 'ink']


def bins():
    return pl.DataFrame({'edge': ['0-1', '1-4', '4-10'], 'count': [2.0, None, 3.0]})


def curve():
    return pl.DataFrame({
        'x': [0.0, 1.0, 2.0, 3.0, 4.0],
        'y': [0.05, 0.2, 0.5, 0.2, 0.05],
        'cohort': ['East', 'East', 'East', 'East', 'East'],
    })


def curves():
    rows = []
    for name, shift in (('East', 0.0), ('West', 0.15)):
        for x, y in ((0.0, 0.05), (1.0, 0.4), (2.0, 0.3), (3.0, 0.1)):
            rows.append({'x': x, 'y': y + shift, 'cohort': name})
    return pl.DataFrame(rows)


def summaries():
    return pl.DataFrame({
        'label': ['East', 'West'],
        'lo': [0.0, 1.0],
        'q1': [1.0, 2.0],
        'median': [2.0, 3.5],
        'q3': [4.0, 5.0],
        'hi': [6.0, 7.0],
    })


@pytest.mark.parametrize('theme', THEMES)
def test_histogram_bins_touch_and_keep_a_missing_count(theme):
    c = _engine_Distribution(bins(), 'edge', 'count', kind='histogram', theme=theme, title='Supplied counts')
    series = c.option['series'][0]
    assert c._recipe['family'] == 'Distribution'
    assert c._recipe['args']['kind'] == 'histogram'
    assert series['type'] == 'bar'
    assert series['barCategoryGap'] == '0%'
    assert series['barGap'] == '0%'
    assert 'barMaxWidth' not in series
    assert series['itemStyle']['borderRadius'] == 0
    assert series['itemStyle']['color']['type'] == 'linear'
    source = c.option['dataset'][0]['source']
    assert source['count'][1] is None
    assert c.height == 460


def test_histogram_native_color_and_gap_win():
    native = {'series': [{'itemStyle': {'color': '#123456', 'borderRadius': 6}, 'barCategoryGap': '20%', 'barMaxWidth': 18}]}
    c = _engine_Distribution(bins(), 'edge', 'count', kind='histogram', native=native)
    series = c.option['series'][0]
    assert series['itemStyle']['color'] == '#123456'
    assert series['itemStyle']['borderRadius'] == 6
    assert series['barCategoryGap'] == '20%'
    assert series['barMaxWidth'] == 18


def test_density_fill_is_quiet_and_reopens(tmp_path):
    c = _engine_Distribution(curve(), x='x', y='y', kind='density', theme='editorial', zoom=False)
    series = c.option['series'][0]
    assert series['type'] == 'line'
    assert series['showSymbol'] is False
    assert series['lineStyle']['width'] == 2.5
    assert series['areaStyle']['opacity'] == 0.30
    assert series['areaStyle']['color'] == '#2458A6' or isinstance(series['areaStyle']['color'], str)
    assert 'endLabel' not in series
    path = tmp_path / 'density.vi'
    c.save(path)
    opened = _engine_open_chart(path)
    assert opened._recipe['family'] == 'Distribution'
    assert opened.option['series'][0]['areaStyle']['opacity'] == 0.30
    assert opened.option['series'][0]['showSymbol'] is False
    assert opened.data()['y'].to_list() == curve()['y'].to_list()
    themed = opened._customize(theme='aurora')
    assert themed.option['series'][0]['areaStyle']['opacity'] == 0.30
    assert opened.option['series'][0]['lineStyle']['color'] == c.option['series'][0]['lineStyle']['color']


def test_grouped_densities_keep_both_supplied_curves():
    c = _engine_Distribution(curves(), 'x', 'y', group='cohort', kind='density', theme='aurora', zoom=False)
    assert len(c.option['series']) == 2
    assert all(item['areaStyle']['opacity'] == 0.30 for item in c.option['series'])
    assert all('endLabel' not in item for item in c.option['series'])
    assert c.option['grid']['right'] != 120


def test_qq_pairs_are_points_and_reopen(tmp_path):
    d = pl.DataFrame({'theoretical': [-1.0, 0.0, 1.0], 'observed': [-1.4, None, 1.2]})
    c = _engine_Distribution(d, 'theoretical', 'observed', kind='qq', theme='copper')
    series = c.option['series'][0]
    assert series['type'] == 'scatter'
    assert series['symbolSize'] == 12
    assert series['itemStyle']['borderColor'] == c.option['backgroundColor']
    assert c.option['dataset'][0]['source']['observed'][1] is None
    path = tmp_path / 'qq.vi'
    c.save(path)
    opened = _engine_open_chart(path)
    assert opened.option['series'][0]['type'] == 'scatter'
    assert opened.data()['observed'].null_count() == 1


@pytest.mark.parametrize('theme', THEMES)
def test_boxes_use_a_translucent_quartile_and_keep_the_five_numbers(theme):
    c = _engine_Boxes(summaries(), 'label', 'lo', 'q1', 'median', 'q3', 'hi', theme=theme, title='Supplied summaries')
    series = c.option['series'][0]
    assert series['type'] == 'boxplot'
    assert series['name'] == 'Supplied summary'
    assert series['data'] == [[0.0, 1.0, 2.0, 4.0, 6.0], [1.0, 2.0, 3.5, 5.0, 7.0]]
    assert series['boxWidth'] == [8, 42]
    assert series['itemStyle']['color'].startswith('rgba(')
    assert series['itemStyle']['borderWidth'] == 1.5
    assert series['itemStyle']['borderColor'].startswith('#')
    other = _engine_Boxes(summaries(), 'label', 'lo', 'q1', 'median', 'q3', 'hi', theme='studio')
    c._customize(theme='ink')
    assert other.option['series'][0]['data'] == [[0.0, 1.0, 2.0, 4.0, 6.0], [1.0, 2.0, 3.5, 5.0, 7.0]]
    assert other.option['backgroundColor'] != '#FFFFFF'


def test_box_native_color_wins():
    c = _engine_Boxes(summaries(), 'label', 'lo', 'q1', 'median', 'q3', 'hi', native={'series': [{'itemStyle': {'color': '#123456'}}]})
    assert c.option['series'][0]['itemStyle']['color'] == '#123456'
    assert c.option['series'][0]['data'][0] == [0.0, 1.0, 2.0, 4.0, 6.0]


def test_residual_origin_is_a_line_at_zero_and_values_stay():
    d = pl.DataFrame({'fitted': [1.0, 2.0, 3.0], 'residual': [-0.4, None, 0.2]})
    c = _engine_Diagnostics(d, 'fitted', 'residual', kind='residuals', theme='nocturne')
    series = c.option['series'][0]
    assert series['type'] == 'scatter'
    assert series['markLine']['data'][0]['yAxis'] == 0
    assert c.option['dataset'][0]['source']['residual'][1] is None
    assert c.option['yAxis']['min'] < 0 < c.option['yAxis']['max']
    owned = _engine_Diagnostics(d, 'fitted', 'residual', native={'series': [{'markLine': {'data': [{'yAxis': 4}]}}]})
    assert owned.option['series'][0]['markLine']['data'][0]['yAxis'] == 4


def test_diagnostics_reopen_keeps_the_missing_residual(tmp_path):
    d = pl.DataFrame({'fitted': [1.0, 2.0, 3.0], 'residual': [-0.2, None, 0.4]})
    c = _engine_Diagnostics(d, 'fitted', 'residual', theme='studio')
    path = tmp_path / 'residuals.vi'
    c.save(path)
    opened = _engine_open_chart(path)
    assert opened.data().get_column('residual').to_list()[1] is None
    assert opened.option['series'][0]['markLine']['data'][0]['yAxis'] == 0
    assert opened.option['yAxis']['min'] == -0.24
    assert opened.option['yAxis']['max'] == 0.44


def test_residual_padding_prints_short_and_caller_bounds_stay():
    import json
    d = pl.DataFrame({'fitted': [1.0, 2.0, 3.0], 'residual': [-0.42, 0.1, 0.55]})
    c = _engine_Diagnostics(d, 'fitted', 'residual', theme='studio')
    lo, hi = c.option['yAxis']['min'], c.option['yAxis']['max']
    assert lo == -0.48 and hi == 0.61
    assert lo <= -0.42 and hi >= 0.55
    assert '9999' not in json.dumps([lo, hi])
    owned = _engine_Diagnostics(d, 'fitted', 'residual', native={'yAxis': {'min': -1.23456789, 'max': 2}})
    assert owned.option['yAxis']['min'] == -1.23456789
    assert owned.option['yAxis']['max'] == 2


def test_calibration_uses_the_unit_square_only_when_the_coordinates_already_fit():
    inside = pl.DataFrame({'predicted': [0.0, 0.5, 1.0], 'observed': [0.1, 0.4, 0.9]})
    c = _engine_Diagnostics(inside, 'predicted', 'observed', kind='calibration', theme='studio')
    assert c.option['series'][0]['type'] == 'line'
    assert 'areaStyle' not in c.option['series'][0]
    assert c.option['xAxis']['min'] == 0 and c.option['xAxis']['max'] == 1
    assert c.option['yAxis']['min'] == 0 and c.option['yAxis']['max'] == 1
    outside = pl.DataFrame({'predicted': [0.0, 1.2], 'observed': [0.2, 0.8]})
    raw = _engine_Diagnostics(outside, 'predicted', 'observed', kind='roc')
    assert raw.option['series'][0]['type'] == 'line'
    assert 'min' not in raw.option['xAxis'] and 'min' not in raw.option['yAxis']
    limited = _engine_Diagnostics(inside, 'predicted', 'observed', kind='roc', native={'xAxis': {'min': -0.2, 'max': 1.2}})
    assert limited.option['xAxis']['min'] == -0.2
    assert limited.option['yAxis']['min'] == 0 and limited.option['yAxis']['max'] == 1
