import polars as pl

import plotengine as pe

radar = pl.DataFrame(
    {
        'profile': ['Harbor', 'Market'],
        'clarity': [8.0, 6.0],
        'coverage': [7.0, 9.0],
        'stability': [6.0, 7.0],
        'speed': [9.0, 5.0],
    },
)

print(radar)

chart = pe.Radar(
    data=radar,
    variables=['clarity', 'coverage', 'stability', 'speed'],
    bounds={
        'clarity': [0, 10],
        'coverage': [0, 10],
        'stability': [0, 10],
        'speed': [0, 10],
    },
    label='profile',
    TitleParams=pe.TitleParams(
        text='Profiles',
    ),
    RadarParams=pe.RadarParams(
        radius='68%',
        center=['50%', '45%'],
    ),
)
