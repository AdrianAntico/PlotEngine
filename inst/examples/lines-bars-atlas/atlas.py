"""Installed public VI. All CSVs are explicitly illustrative supplied display fixtures."""
from pathlib import Path
import sys
import polars as pl
import plotengine as vi

HERE = Path(__file__).parent
OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)
d = pl.read_csv(HERE / 'signals.csv')
b = pl.read_csv(HERE / 'categories.csv')
band = pl.read_csv(HERE / 'band.csv')
falls = pl.read_csv(HERE / 'waterfall.csv')
ranges = pl.read_csv(HERE / 'ranges.csv')
scenarios = pl.read_csv(HERE / 'scenarios.csv')
event = d.row(30, named=True)
steady = scenarios.filter(pl.col('scenario') == 'Steady')
shift = scenarios.filter(pl.col('scenario') == 'Shift')

charts = {
    'line-comparison': vi.Lines(
        data=d,
        x='step',
        y=['alpha', 'beta', 'gamma'],
        theme='nocturne',
        TitleParams=vi.TitleParams(text='Supplied signals, missing gap intact'),
    ),
    'line-reference': vi.Lines(
        data=d,
        x='step',
        y='alpha',
        layers=[vi.layer(
            'reference',
            name='Supplied reference',
            line_type='dashed',
            color='#CC7A45',
        )],
        theme='editorial',
        TitleParams=vi.TitleParams(text='A reference, not an estimated trend'),
    ),
    'line-event': vi.Lines(
        data=d,
        x='step',
        y='alpha',
        theme='aurora',
        TitleParams=vi.TitleParams(text='Literal event on a supplied coordinate'),
        native={'series': [{'markPoint': {'symbol': 'pin', 'symbolSize': 45, 'label': {'formatter': 'A'}, 'data': [{'name': 'Illustrative event A', 'coord': [event['step'], event['alpha']]}]}}]},
    ),
    'line-step': vi.Lines(
        data=b,
        x='order',
        y='state',
        theme='copper',
        TitleParams=vi.TitleParams(text='Declared discrete states'),
        native={'series': [{'step': 'end'}]},
    ),
    'line-navigation': vi.Lines(
        data=d,
        x='step',
        y='beta',
        theme='studio',
        TitleParams=vi.TitleParams(text='Explore supplied observations'),
        zoom=True,
    ),
    'line-mixed': vi.Lines(
        data=d,
        x='step',
        y='alpha',
        layers=[vi.layer(
            'beta',
            type='bar',
            name='Supplied beta',
            opacity=.45,
        )],
        theme='ink',
        zoom=False,
        TitleParams=vi.TitleParams(text='Line and bars, one supplied table'),
    ),
    'line-axes': vi.Lines(
        data=d,
        x='step',
        y='alpha',
        layers=[vi.layer('net', type='bar', axis=1, name='Supplied net', opacity=0.55)],
        y_label='Alpha',
        secondary_label='Net',
        theme='ink',
        zoom=False,
        TitleParams=vi.TitleParams(text='Two supplied measures, two axes'),
    ),
    'line-band': vi.Areas(
        data=band,
        x='step',
        y=['lower_edge', 'band_width'],
        stacked=True,
        show_symbol=False,
        theme='aurora',
        TitleParams=vi.TitleParams(text='Supplied lower edge and supplied width'),
        layers=[vi.layer('estimate', type='line', name='Supplied estimate', line_width=2.5, color='#1D4E89')],
        native={'series': [
            {'showSymbol': False, 'lineStyle': {'opacity': 0}, 'areaStyle': {'color': 'transparent'}, 'itemStyle': {'color': 'transparent'}},
            {'showSymbol': False, 'areaStyle': {'opacity': 0.35}},
        ], 'legend': {'data': ['Supplied estimate']}},
    ),
    'bar-ranked': vi.Bars(
        data=b,
        x='category',
        y='a',
        horizontal=True,
        theme='nocturne',
        TitleParams=vi.TitleParams(text='Caller-supplied order'),
        native={'yAxis': {'inverse': True}},
    ),
    'bar-grouped': vi.Bars(
        data=b,
        x='category',
        y=['a', 'b'],
        theme='editorial',
        TitleParams=vi.TitleParams(text='Two supplied components'),
    ),
    'bar-stacked': vi.Bars(
        data=b,
        x='category',
        y=['a', 'b'],
        stacked=True,
        theme='aurora',
        TitleParams=vi.TitleParams(text='Complete supplied components'),
    ),
    'bar-diverging': vi.Bars(
        data=b,
        x='category',
        y='change',
        theme='copper',
        TitleParams=vi.TitleParams(text='Supplied signed values'),
        native={'series': [{'markLine': {'silent': True, 'symbol': 'none', 'data': [{'yAxis': 0, 'name': 'Zero'}]}}]},
    ),
    'bar-marker': vi.Bars(
        data=b,
        x='category',
        y='a',
        layers=[vi.layer(
            'goal',
            type='scatter',
            name='Supplied reference',
            symbol_size=12,
            color='#D35B65',
        )],
        theme='studio',
        TitleParams=vi.TitleParams(text='Columns and supplied reference marks'),
    ),
    'bar-progress': vi.Bars(
        data=b,
        x='category',
        y='progress',
        horizontal=True,
        xlim=(0, 100),
        theme='ink',
        TitleParams=vi.TitleParams(text='Supplied percentages, explicit domain'),
        native={'series': [{'showBackground': True, 'backgroundStyle': {'color': 'rgba(148,163,184,0.28)'}, 'barWidth': 14}], 'yAxis': {'inverse': True}},
    ),
    'bar-waterfall': vi.Bars(
        data=falls,
        x='step',
        y=['anchor', 'gain', 'drop', 'total'],
        stacked=True,
        theme='editorial',
        TitleParams=vi.TitleParams(text='Supplied waterfall geometry'),
        labels=False,
        native={'series': [
            {'name': 'Supplied anchor', 'itemStyle': {'color': 'transparent'}, 'emphasis': {'disabled': True}},
            {'name': 'Supplied gain', 'itemStyle': {'color': '#2A9D8F'}},
            {'name': 'Supplied drop', 'itemStyle': {'color': '#E07A5F'}},
            {'name': 'Supplied total', 'itemStyle': {'color': '#1D4E89'}},
        ], 'legend': {'data': ['Supplied gain', 'Supplied drop', 'Supplied total']}},
    ),
    'bar-lollipop': vi.Bars(
        data=b,
        x='category',
        y='a',
        horizontal=True,
        theme='studio',
        TitleParams=vi.TitleParams(text='Supplied value, stem from the baseline'),
        labels=False,
        native={'series': [{'barWidth': 4}], 'yAxis': {'inverse': True}},
        layers=[vi.layer('a', type='scatter', name='Supplied value', symbol_size=14, color='#1D4E89')],
    ),
    'bar-range': vi.Bars(
        data=ranges,
        x='category',
        y=['origin', 'reach'],
        stacked=True,
        horizontal=True,
        labels=False,
        theme='nocturne',
        TitleParams=vi.TitleParams(text='Supplied origin, reach, and end'),
        native={'series': [
            {'itemStyle': {'color': 'transparent'}, 'emphasis': {'disabled': True}, 'barWidth': 3},
            {'itemStyle': {'color': '#7EB6D9'}, 'barWidth': 3},
        ], 'yAxis': {'inverse': True}, 'legend': {'show': False}},
        layers=[
            vi.layer('origin', type='scatter', name='Supplied origin', symbol_size=11, color='#8FB4C9'),
            vi.layer('end', type='scatter', name='Supplied end', symbol_size=14, color='#E7F6FF'),
        ],
    ),
}

def spark(column, title):
    return vi.Areas(
        data=d,
        x='step',
        y=column,
        theme='nocturne',
        height=150,
        TitleParams=vi.TitleParams(text=title),
        show_symbol=False,
        area_gradient=True,
        zoom=False,
        native={
            'xAxis': {'show': False},
            'yAxis': {'show': False},
            'legend': {'show': False},
            'toolbox': {'show': False},
            'grid': {'top': 36, 'right': 12, 'bottom': 12, 'left': 12},
        },
    )

def panel(column):
    return vi.Lines(
        data=d,
        x='step',
        y=column,
        theme='editorial',
        ylim=(0, 90),
        keys='step',
        selection_group='supplied-step',
        TitleParams=vi.TitleParams(text=column),
        height=280,
        show_symbol=False,
        zoom=False,
        native={'series': [{'triggerLineEvent': True}]},
    )

def scenario_bars(frame, title):
    return vi.Bars(
        data=frame,
        x='step',
        y='amount',
        theme='nocturne',
        TitleParams=vi.TitleParams(text=title),
        keys='step',
        selection_group='scenario-step',
        height=320,
    )

charts['line-sparks'] = vi.Display(
    spark('alpha', 'Alpha'),
    spark('beta', 'Beta'),
    spark('gamma', 'Gamma'),
    columns=3,
    height=150,
)
charts['line-multiples'] = vi.Display(
    panel('alpha'),
    panel('beta'),
    panel('gamma'),
    columns=3,
    height=280,
)
charts['line-scenarios'] = vi.Evolution(
    scenarios,
    'step',
    'state',
    time='edition',
    keys='step',
    scenario='scenario',
    type='line',
    theme='copper',
    title='Declared steps by supplied scenario',
    native={'series': [{'step': 'end'}]},
)
charts['bar-scenarios'] = vi.Display(
    scenario_bars(steady, 'Steady amounts'),
    scenario_bars(shift, 'Shift amounts'),
    columns=2,
    height=320,
)

for name, chart in charts.items():
    path = OUT / (name + '.vi')
    chart.save(path)
    restored = vi.open_chart(path)
    restored.export(OUT / (name + '.html'))
    for ref in chart.data_refs:
        assert chart.data(ref).equals(restored.data(ref)), (name, ref)
print('Public Python create/save/reopen/export workflows; supplied tables exact')
