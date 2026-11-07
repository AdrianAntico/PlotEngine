import polars as pl

import plotengine as pe

heat_block = pl.DataFrame(
    {
        'x': [
            'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Mon', 'Tue', 'Wed', 'Thu',
            'Fri', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Mon', 'Tue', 'Wed',
            'Thu', 'Fri',
        ],
        'y': [
            'Open', 'Open', 'Open', 'Open', 'Open', 'Midday', 'Midday',
            'Midday', 'Midday', 'Midday', 'Open', 'Open', 'Open', 'Open',
            'Open', 'Midday', 'Midday', 'Midday', 'Midday', 'Midday',
        ],
        'value': [
            22.0, 24.0, 26.0, 25.0, 28.0, 41.0, 44.0, 48.0, 46.0, 52.0,
            14.0, 16.0, 18.0, 17.0, 30.0, 28.0, 31.0, 33.0, 36.0, 44.0,
        ],
        'block': [
            'Floor', 'Floor', 'Floor', 'Floor', 'Floor', 'Floor', 'Floor',
            'Floor', 'Floor', 'Floor', 'Patio', 'Patio', 'Patio', 'Patio',
            'Patio', 'Patio', 'Patio', 'Patio', 'Patio', 'Patio',
        ],
    },
)

print(heat_block)

chart = pe.Heatmap(
    data=heat_block,
    x='x',
    y='y',
    value='value',
    TitleParams=pe.TitleParams(
        text='Grid',
    ),
    group='block',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
)
