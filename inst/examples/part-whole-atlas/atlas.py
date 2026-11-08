"""Installed public VI. The CSVs are illustrative display fixtures, not estimated shares."""
from pathlib import Path
import sys
import polars as pl
import plotengine as vi

HERE = Path(__file__).parent
OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)
shares = pl.read_csv(HERE / 'shares.csv')
donut = pl.read_csv(HERE / 'donut.csv')
many = pl.read_csv(HERE / 'many.csv')
rose = pl.read_csv(HERE / 'rose.csv')
aurora = pl.read_csv(HERE / 'aurora.csv')
NATIVE = ['#B4532A', '#1C1917', '#78716C', '#A8A29E', '#44403C']


def pairs(table):
    return list(zip(table['name'].to_list(), table['value'].to_list()))


charts = {
    'pie-shares': vi.Pie(
        shares, 'name', 'value', theme='studio', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Supplied channel values'),
    ),
    'donut': vi.Pie(
        donut, 'name', 'value', hole=58, theme='nocturne', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Supplied regional values'),
    ),
    'pie-many': vi.Pie(
        many, 'name', 'value', theme='editorial', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Supplied channel values, including a zero'),
    ),
    'rose': vi.Pie(
        rose, 'name', 'value', rose='radius', theme='copper', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Supplied quarter values'),
    ),
    'pie-native': vi.Pie(
        shares, 'name', 'value', theme='ink', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Native slice colors'),
        native={
            'color': NATIVE,
            'series': [{'itemStyle': {'borderColor': '#1C1917'}}],
        },
    ),
    'pie-aurora': vi.Pie(
        aurora, 'name', 'value', theme='aurora', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Supplied owned, partner, and field values'),
    ),
}


def series_rows(chart):
    return [(row['name'], row['value']) for row in chart.option['series'][0]['data']]


for stem, chart in charts.items():
    path = OUT / (stem + '.vi')
    chart.save(path)
    restored = vi.open_chart(path)
    assert series_rows(chart) == series_rows(restored), stem
    restored.export(OUT / (stem + '.html'))

opened = vi.open_chart(OUT / 'pie-shares.vi')
assert series_rows(opened) == pairs(shares)
assert opened.option['series'][0]['radius'] == ['0%', '72%']
assert opened.option['series'][0]['label']['formatter'] == '{b}\n{c}'
assert '{d}' not in opened.option['series'][0]['label']['formatter']
assert opened.option['legend']['show'] is False
assert opened.option['aria']['decal']['show'] is False
assert opened.option['series'][0]['itemStyle']['borderColor'] == opened.option['backgroundColor']
assert all(isinstance(color, str) for color in opened.option['color'][:5])

opened = vi.open_chart(OUT / 'donut.vi')
assert opened.option['series'][0]['radius'] == ['58%', '72%']
assert series_rows(opened) == pairs(donut)

opened = vi.open_chart(OUT / 'pie-many.vi')
assert series_rows(opened) == pairs(many)
assert opened.option['series'][0]['data'][-1]['value'] == 0
assert opened.option['legend']['show'] is True

opened = vi.open_chart(OUT / 'rose.vi')
assert opened.option['series'][0]['roseType'] == 'radius'
assert opened.option['series'][0]['radius'][1] == '72%'
assert series_rows(opened) == pairs(rose)

opened = vi.open_chart(OUT / 'pie-native.vi')
assert opened.option['color'][:5] == NATIVE
assert opened.option['series'][0]['itemStyle']['borderColor'] == '#1C1917'
assert series_rows(opened) == pairs(shares)

opened = vi.open_chart(OUT / 'pie-aurora.vi')
assert series_rows(opened) == pairs(aurora)
assert opened.option['series'][0]['itemStyle']['borderColor'] == opened.option['backgroundColor']
print('Public Python create/save/reopen/export workflows; supplied slice values exact')
