"""Supplied part-to-whole slices keep their values and gain a distinct presentation."""
# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Pie as _engine_Pie
from plotengine._data import VIError as _engine_VIError
from plotengine.core import open_chart as _engine_open_chart
from pathlib import Path

import polars as pl
import pytest



THEMES = ['studio', 'nocturne', 'editorial', 'aurora', 'copper', 'ink']


def slices(n=4, zero=False):
    names = [f'Stage {i}' for i in range(1, n + 1)]
    values = [float(i * 10) for i in range(1, n + 1)]
    if zero:
        values[-1] = 0.0
    return pl.DataFrame({'name': names, 'value': values})


def named(option):
    return [(row['name'], row['value']) for row in option['series'][0]['data']]


@pytest.mark.parametrize('theme', THEMES)
def test_pie_keeps_supplied_slices_and_uses_solid_paper_gaps(theme, tmp_path: Path):
    chart = _engine_Pie(slices(zero=True), 'name', 'value', theme=theme, title='Supplied shares')
    option = chart.option
    assert named(option) == [('Stage 1', 10.0), ('Stage 2', 20.0), ('Stage 3', 30.0), ('Stage 4', 0.0)]
    assert option['series'][0]['radius'] == ['0%', '72%']
    assert option['series'][0]['label']['formatter'] == '{b}\n{c}'
    assert '{d}' not in option['series'][0]['label']['formatter']
    assert option['series'][0]['label']['show'] is True
    assert option['legend']['show'] is False
    assert option['aria']['decal']['show'] is False
    assert all(isinstance(color, str) and color.startswith('#') for color in option['color'][:4])
    assert option['series'][0]['itemStyle']['borderColor'] == option['backgroundColor']
    path = tmp_path / 'pie.vi'
    chart.save(path)
    again = _engine_open_chart(path)
    assert named(again.option) == named(option)
    assert again.option['series'][0]['radius'] == ['0%', '72%']


def test_donut_rose_many_slices_and_native_priority():
    donut = _engine_Pie(slices(), 'name', 'value', hole=58, theme='nocturne')
    assert donut.option['series'][0]['radius'] == ['58%', '72%']
    assert donut.option['series'][0]['itemStyle']['borderWidth'] == 3
    assert 'roseType' not in donut.option['series'][0]
    rose = _engine_Pie(slices(), 'name', 'value', rose='radius', theme='copper')
    assert rose.option['series'][0]['roseType'] == 'radius'
    assert rose.option['series'][0]['radius'] == ['0%', '72%']
    assert rose.option['media'][0]['option']['series'][0]['label']['formatter'] == '{b}\n{c}'
    assert rose.option['media'][0]['option']['series'][0]['label']['position'] == 'outside'
    many = _engine_Pie(slices(8), 'name', 'value', theme='editorial')
    assert many.option['legend']['show'] is True
    assert many.option['series'][0]['labelLayout']['hideOverlap'] is True
    assert len(many.option['series'][0]['data']) == 8
    native = _engine_Pie(
        slices(), 'name', 'value', theme='ink',
        native={'color': ['#111111', '#222222', '#333333', '#444444'],
                'aria': {'decal': {'show': True}},
                'series': [{'itemStyle': {'borderColor': '#abcdef'}}]},
    )
    assert native.option['color'][:4] == ['#111111', '#222222', '#333333', '#444444']
    assert native.option['aria']['decal']['show'] is True
    assert native.option['series'][0]['itemStyle']['borderColor'] == '#abcdef'
    assert named(native.option)[0] == ('Stage 1', 10.0)
    edited = native._customize(theme='aurora')
    assert edited.option['series'][0]['itemStyle']['borderColor'] == '#abcdef'
    assert named(edited.option) == named(native.option)
    plain = _engine_Pie(slices(), 'name', 'value', theme='studio')
    moved = plain._customize(theme='nocturne')
    assert moved.option['series'][0]['itemStyle']['borderColor'] == moved.option['backgroundColor']
    assert moved.option['series'][0]['itemStyle']['borderColor'] != plain.option['backgroundColor']
    assert named(moved.option) == named(plain.option)


def test_hole_and_rose_validation_and_missing_value():
    with pytest.raises(_engine_VIError):
        _engine_Pie(slices(), 'name', 'value', hole=True)
    with pytest.raises(_engine_VIError):
        _engine_Pie(slices(), 'name', 'value', hole=91)
    with pytest.raises(_engine_VIError):
        _engine_Pie(slices(), 'name', 'value', rose=True)
    missing = pl.DataFrame({'name': ['A', 'B'], 'value': [4.0, None]})
    chart = _engine_Pie(missing, 'name', 'value')
    assert named(chart.option) == [('A', 4.0), ('B', None)]


def test_narrow_media_is_a_default_and_an_explicit_legend_wins():
    chart = _engine_Pie(slices(), 'name', 'value')
    narrow = next(branch for branch in chart.option['media'] if branch['query'] == {'maxWidth': 420})
    assert narrow['option']['series'][0]['label']['formatter'] == '{c}'
    assert narrow['option']['title']['subtextStyle']['width'] == 240
    assert '{d}' not in narrow['option']['series'][0]['label']['formatter']
    mid = next(branch for branch in chart.option['media'] if branch['query'] == {'maxWidth': 640})
    assert mid['option']['series'][0]['radius'] == ['0%', '54%']
    quiet = _engine_Pie(slices(), 'name', 'value', labels=False, legend='none')
    assert 'media' not in quiet.option or not any(
        branch.get('option', {}).get('series', [{}])[0].get('label', {}).get('formatter') == '{c}'
        for branch in quiet.option.get('media', [])
    )
    shown = chart._customize(legend='bottom')
    assert shown.option['legend']['show'] is True
    assert named(shown.option) == named(chart.option)


def test_reopen_keeps_hole_rose_and_a_theme_edit_keeps_the_other_chart(tmp_path: Path):
    first = _engine_Pie(slices(), 'name', 'value', hole=58, theme='nocturne', title='Donut')
    second = _engine_Pie(slices(3), 'name', 'value', rose='area', theme='copper', title='Rose')
    first.save(tmp_path / 'donut.vi')
    second.save(tmp_path / 'rose.vi')
    opened = _engine_open_chart(tmp_path / 'donut.vi')
    other = _engine_open_chart(tmp_path / 'rose.vi')
    edited = opened._customize(theme='editorial')
    assert edited.option['series'][0]['radius'] == ['58%', '72%']
    assert named(edited.option) == named(first.option)
    assert other.option['series'][0]['roseType'] == 'area'
    assert named(other.option) == named(second.option)
    assert other.option['series'][0]['itemStyle']['borderColor'] == other.option['backgroundColor']
