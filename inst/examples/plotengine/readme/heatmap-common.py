import polars as pl

import plotengine as pe

heat = pl.DataFrame(
    {
        'x': [
            'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue',
            'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu',
            'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
            'Sun',
        ],
        'y': [
            'Open', 'Open', 'Open', 'Open', 'Open', 'Open', 'Open',
            'Midday', 'Midday', 'Midday', 'Midday', 'Midday', 'Midday',
            'Midday', 'Afternoon', 'Afternoon', 'Afternoon', 'Afternoon',
            'Afternoon', 'Afternoon', 'Afternoon', 'Close', 'Close',
            'Close', 'Close', 'Close', 'Close', 'Close',
        ],
        'value': [
            22.0, 24.0, 26.0, 25.0, 28.0, 18.0, 12.0, 41.0, 44.0, 48.0,
            46.0, 52.0, 49.0, 33.0, 36.0, 38.0, 40.0, 42.0, 55.0, 58.0,
            36.0, 18.0, 19.0, 21.0, 23.0, 34.0, 40.0, 22.0,
        ],
    },
)

print(heat)

chart = pe.Update(
    pe.Heatmap(
        data=heat,
        x='x',
        y='y',
        value='value',
        TitleParams=pe.TitleParams(
            text='Grid',
        ),
    ),
    AxisParams=pe.ComponentsParams(
        pe.AxisParams(
            axis='x',
            name='Column',
        ),
        pe.AxisParams(
            axis='y',
            name='Row',
        ),
    ),
)
