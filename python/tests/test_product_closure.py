"""Regression coverage for the product-closure findings."""
import datetime
from pathlib import Path

import polars as pl
import pytest

import plotengine as pe
from plotengine.charts import Lines as engine_lines


def test_discover_lists_exported_families_and_one_constructor():
    index = pe.Discover()
    assert 'Lines' in index['families'] and 'Calendar' in index['families']
    assert len(index['families']) >= 33
    assert 'nocturne' in index['themes'] and len(index['themes']) == 32
    assert index['example'] == "Discover('Lines')"
    card = pe.Discover('Lines')
    assert card['roles'] == ['x', 'y']
    assert 'x' in card['parameters'] and 'y' in card['parameters']
    assert 'doc' not in card and len(str(card)) < 8000
    with pytest.raises(ValueError, match='Discover'):
        pe.Discover('vi_discover')


def test_date_columns_use_elapsed_time_and_explicit_category_still_wins():
    data = pl.DataFrame({
        'day': [datetime.date(2026, 1, 1), datetime.date(2026, 1, 2), datetime.date(2026, 1, 20)],
        'amount': [10., 12., 18.],
    })
    chart = pe.Lines(data, x='day', y='amount')
    assert chart.option['xAxis']['type'] == 'time'
    assert chart.option['useUTC'] is True
    assert chart.option['dataset'][0]['source']['day'] == ['2026-01-01', '2026-01-02', '2026-01-20']
    assert chart.data().equals(data)
    categorical = pe.Lines(data, x='day', y='amount', XAxisParams=pe.XAxisParams(type='category'))
    assert categorical.option['xAxis']['type'] == 'category'
    assert categorical.option['dataset'][0]['source']['day'] == ['2026-01-01', '2026-01-02', '2026-01-20']
    assert pe.Bars(data, x='day', y='amount').option['xAxis']['type'] == 'category'
    naive = pl.DataFrame({'t': [datetime.datetime(2026, 1, 1), datetime.datetime(2026, 1, 20)], 'amount': [1., 2.]})
    assert engine_lines(naive, 't', 'amount').option['xAxis']['type'] == 'category'
    literal = pe.Lines(data.with_columns(pl.col('day').cast(pl.String)), x='day', y='amount')
    assert literal.option['xAxis']['type'] == 'category'


def test_explicit_calendar_cell_size_releases_stretch_or_refuses():
    data = pl.DataFrame({'day': [datetime.date(2026, 1, 1), datetime.date(2026, 1, 3)], 'value': [1., 4.]})
    sized = pe.Calendar(data, date='day', value='value', CalendarParams=pe.CalendarParams(cellSize=12))
    calendar = sized.option['calendar']
    assert calendar['cellSize'] == 12
    assert 'right' not in calendar and 'bottom' not in calendar and 'width' not in calendar and 'height' not in calendar
    assert sized.data().equals(data)
    pair = pe.Calendar(data, date='day', value='value', CalendarParams=pe.CalendarParams(cellSize=[18, 18], right=None, bottom=None))
    assert pair.option['calendar']['cellSize'] == [18, 18]
    assert 'right' not in pair.option['calendar'] and 'bottom' not in pair.option['calendar']
    partial = pe.Calendar(data, date='day', value='value', CalendarParams=pe.CalendarParams(cellSize=['auto', 28]))
    assert partial.option['calendar']['cellSize'] == ['auto', 28]
    assert 'bottom' not in partial.option['calendar'] and partial.option['calendar']['right'] == 24
    with pytest.raises(pe.VIError if hasattr(pe, 'VIError') else Exception, match='VI_CALENDAR'):
        pe.Calendar(data, date='day', value='value', CalendarParams=pe.CalendarParams(cellSize=12, right=40))


def test_grouped_endpoint_labels_keep_values_and_request_a_vertical_shift():
    data = pl.DataFrame({
        'month': ['Jan', 'Feb', 'Mar', 'Apr'] * 2,
        'region': ['Harbor'] * 4 + ['Market'] * 4,
        'amount': [10., 12., 11., 18., 9., 14., 13., 18.25],
    })
    chart = pe.Lines(data, x='month', y='amount', group='region', theme='journal', TitleParams=pe.TitleParams(text='Harbor and Market'))
    assert chart.data().equals(data)
    labels = [series['endLabel'] for series in chart.option['series']]
    assert all(item['show'] is True and item['formatter'] == '{a}' for item in labels)
    assert all(series['labelLayout']['moveOverlap'] == 'shiftY' for series in chart.option['series'])
    source = Path(pe.__file__).parent.joinpath('assets', 'plotengine.js').read_text(encoding='utf-8')
    assert 'function separateEndLabels' in source


def test_installed_agent_instructions_use_discover():
    root = Path(__file__).resolve().parents[2]
    current = (root / 'inst' / 'AGENT_USABILITY.md').read_text(encoding='utf-8')
    effectiveness = (root / 'inst' / 'AGENT_EFFECTIVENESS.md').read_text(encoding='utf-8')
    assert 'Discover()' in current and 'vi_discover' not in current
    assert 'Discover()' in effectiveness and 'vi_discover' not in effectiveness
