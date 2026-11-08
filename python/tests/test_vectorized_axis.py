"""Vectorized AxisParams and the canonical grouped, stacked, stepped and smoothed charts."""
import polars as pl
import pytest
import plotengine as pe


def frame():
    return pl.DataFrame({
        'month': ['Jan', 'Feb', 'Mar'],
        'revenue': [10.0, 12.0, 9.0],
        'margin': [1.0, 1.5, 0.8],
        'group': ['A', 'A', 'B'],
    })


def axes(option, key):
    value = option[key]
    return value if isinstance(value, list) else [value]


def test_acceptance_call_preserves_three_axes_and_broadcasts_scalars():
    native = pe.AxisParams(
        axis=['y', 'y', 'x'],
        name=['Revenue', 'Margin', 'Month'],
        position=['left', 'right', 'bottom'],
        nameGap=25,
    ).native()
    assert native == {
        'yAxis': [
            {'name': 'Revenue', 'nameGap': 25, 'position': 'left'},
            {'name': 'Margin', 'nameGap': 25, 'position': 'right'},
        ],
        'xAxis': {'name': 'Month', 'nameGap': 25, 'position': 'bottom'},
    }
    assert pe.AxisParams(axis='y', name='Revenue').native() == {'yAxis': {'name': 'Revenue'}}
    assert pe.YAxisParams(name='Revenue').native() == {'name': 'Revenue'}
    assert pe.XAxisParams(name='Month').native() == {'name': 'Month'}


def test_vectors_must_match_the_target_count_and_native_arrays_stay_atomic():
    with pytest.raises(ValueError, match='does not match 3 axis targets'):
        pe.AxisParams(axis=['y', 'y', 'x'], name=['Revenue', 'Margin'])
    shared = pe.AxisParams(axis=['y', 'x'], boundaryGap=['0%', '10%']).native()
    assert shared['yAxis']['boundaryGap'] == ['0%', '10%']
    assert shared['xAxis']['boundaryGap'] == ['0%', '10%']
    with pytest.raises(ValueError, match='ambiguous'):
        pe.AxisParams(axis=['x', 'x'], coord=[1, 2])
    explicit = pe.AxisParams(
        axis=['x', 'x'],
        coord=pe.perTarget([[1, 2], [3, 4]]),
    ).native()
    assert [axis['coord'] for axis in explicit['xAxis']] == [[1, 2], [3, 4]]


def test_missing_tokens_and_inapplicable_fields_refuse():
    with pytest.raises(ValueError, match='axis types to configure'):
        pe.AxisParams()
    with pytest.raises(ValueError, match='axis type'):
        pe.AxisParams(axis=['y', 'q'])
    with pytest.raises(ValueError, match='missing value'):
        pe.AxisParams(axis=['y', 'x'], name=['Revenue', None])
    with pytest.raises(ValueError, match='missing value'):
        pe.AxisParams(axis=['y', 'x'], nameGap=[25, float('nan')])
    with pytest.raises(ValueError, match='not valid for every targeted axis'):
        pe.AxisParams(axis='y', grid3DIndex=1)
    with pytest.raises(TypeError):
        pe.AxisParams(XAxisParams=pe.XAxisParams(name='Month'))


def test_second_axis_does_not_retarget_series_and_ids_stay_stable(tmp_path):
    data = frame()
    chart = pe.Lines(
        data=data, x='month', y=['revenue', 'margin'],
        AxisParams=pe.AxisParams(
            axis=['y', 'y', 'x'],
            name=['Revenue', 'Margin', 'Month'],
            position=['left', 'right', 'bottom'],
            nameGap=25,
        ),
    )
    option = pe.PlotOption(chart)
    assert [(a['name'], a['position'], a['nameGap']) for a in axes(option, 'yAxis')] == [
        ('Revenue', 'left', 25), ('Margin', 'right', 25),
    ]
    assert [(a['name'], a['position'], a['nameGap']) for a in axes(option, 'xAxis')] == [('Month', 'bottom', 25)]
    assert [s.get('yAxisIndex', 0) for s in option['series']] == [0, 0]
    routed = pe.Lines(
        data=data, x='month', y=['revenue', 'margin'], y_axis=[0, 1],
        AxisParams=pe.AxisParams(axis=['y', 'y'], id=['rev', 'mar'], name=['Revenue', 'Margin']),
    )
    assert [s['yAxisIndex'] for s in pe.PlotOption(routed)['series']] == [0, 1]
    updated = pe.Update(
        routed,
        AxisParams=pe.AxisParams(axis=['y', 'y'], id=['mar', 'rev'], name=['Profit', 'Sales']),
    )
    assert [(a['id'], a['name']) for a in pe.PlotOption(updated)['yAxis']] == [('rev', 'Sales'), ('mar', 'Profit')]
    with pytest.raises(ValueError, match='does not match'):
        pe.Update(routed, AxisParams=pe.AxisParams(axis='y', id='missing', name='Other'))
    path = tmp_path / 'axes.rds'
    pe.Save(updated, path)
    opened = pe.Open(path)
    assert [(a['id'], a['name']) for a in pe.PlotOption(opened)['yAxis']] == [('rev', 'Sales'), ('mar', 'Profit')]


def test_direct_constructors_conflict_with_the_same_role_and_canonical_charts_remain():
    data = frame()
    direct = pe.Lines(
        data=data, x='month', y='revenue',
        XAxisParams=pe.XAxisParams(name='Month'),
        YAxisParams=pe.YAxisParams(name='Revenue'),
    )
    option = pe.PlotOption(direct)
    assert axes(option, 'xAxis')[0]['name'] == 'Month'
    assert axes(option, 'yAxis')[0]['name'] == 'Revenue'
    with pytest.raises(ValueError, match='both'):
        pe.Lines(
            data=data, x='month', y='revenue',
            AxisParams=pe.AxisParams(axis='y', name='A'),
            YAxisParams=pe.YAxisParams(name='B'),
        )
    grouped = pe.Bars(data=data, x='month', y='revenue', group='group', barGap='10%')
    assert pe.PlotOption(grouped)['series'][0]['barGap'] == '10%'
    stacked = pe.Bars(data=data, x='month', y=['revenue', 'margin'], stacked=True)
    assert {s['stack'] for s in pe.PlotOption(stacked)['series']} == {'supplied'}
    areas = pe.Areas(data=data, x='month', y=['revenue', 'margin'], stacked=True)
    assert {s['type'] for s in pe.PlotOption(areas)['series']} == {'line'}
    assert {s['stack'] for s in pe.PlotOption(areas)['series']} == {'supplied'}
    stepped = pe.Lines(data=data, x='month', y='revenue', step='end')
    assert pe.PlotOption(stepped)['series'][0]['step'] == 'end'
    smooth = pe.Lines(data=data, x='month', y='revenue', smooth=True)
    assert pe.PlotOption(smooth)['series'][0]['smooth'] is True
    for name in ('GroupedBars', 'StackedBars', 'StackedAreas', 'StepLines', 'SmoothLines'):
        assert not hasattr(pe, name)
