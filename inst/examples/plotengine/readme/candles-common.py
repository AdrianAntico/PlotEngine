import polars as pl

import plotengine as pe

candles = pl.DataFrame(
    {
        'day': [
            'd01',
            'd02',
            'd03',
            'd04',
            'd05',
            'd06',
            'd07',
            'd08',
            'd09',
            'd10',
            'd11',
            'd12',
        ],
        'open': [
            10.0,
            11.0,
            10.5,
            12.0,
            11.2,
            12.8,
            12.2,
            13.5,
            13.0,
            14.2,
            13.6,
            15.0,
        ],
        'close': [
            11.0,
            10.5,
            12.0,
            11.2,
            12.8,
            12.2,
            13.5,
            13.0,
            14.2,
            13.6,
            15.0,
            14.4,
        ],
        'low': [
            9.0,
            10.0,
            10.2,
            10.8,
            11.0,
            11.6,
            12.0,
            12.4,
            12.8,
            13.1,
            13.4,
            14.0,
        ],
        'high': [
            12.0,
            12.0,
            12.4,
            12.6,
            13.2,
            13.4,
            14.0,
            14.2,
            14.6,
            14.8,
            15.4,
            15.6,
        ],
    },
)

print(candles)

chart = pe.Update(
    pe.Candles(
        data=candles,
        x='day',
        TitleParams=pe.TitleParams(
            text='Sessions',
        ),
    ),
    AxisParams=[pe.AxisParams(axis='y', name='Price')],
)
