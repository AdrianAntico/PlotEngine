import polars as pl

import plotengine as pe

candles_book = pl.DataFrame(
    {
        'day': [
            'd01', 'd02', 'd03', 'd04', 'd05', 'd06', 'd07', 'd08', 'd09',
            'd10', 'd11', 'd12', 'd13', 'd14', 'd15', 'd16',
        ],
        'open': [
            10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2,
            13.6, 15.0, 14.4, 14.8, 15.2, 14.6,
        ],
        'close': [
            11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6,
            15.0, 14.4, 14.8, 15.2, 14.6, 15.4,
        ],
        'low': [
            9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1,
            13.4, 14.0, 14.1, 14.4, 14.2, 14.3,
        ],
        'high': [
            12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8,
            15.4, 15.6, 15.2, 15.8, 15.6, 16.0,
        ],
        'book': [
            'House', 'House', 'House', 'House', 'House', 'House', 'House',
            'House', 'Guest', 'Guest', 'Guest', 'Guest', 'Guest', 'Guest',
            'Guest', 'Guest',
        ],
    },
)

print(candles_book)

chart = pe.Candles(
    data=candles_book,
    x='day',
    TitleParams=pe.TitleParams(
        text='Sessions',
    ),
    group='book',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
)
