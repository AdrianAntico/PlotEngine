import polars as pl

import plotengine as pe

guide_frame = pl.DataFrame(
    {
        't': [1, 2, 3],
        'id': ['a', 'a', 'a'],
        'x': [0.0, 1.0, 2.0],
        'y': [3.0, 5.0, 4.0],
        'heading': ['Open', 'Next', 'Later'],
        'note': ['Start', 'Middle', 'Close'],
        'xmin': [0.0, 0.0, 0.0],
        'xmax': [3.0, 3.0, 3.0],
        'ymin': [0.0, 0.0, 0.0],
        'ymax': [8.0, 8.0, 8.0],
        'px': [0.0, 1.0, 2.0],
        'py': [3.0, 5.0, 4.0],
        'plabel': ['A', 'A', 'A'],
    },
)

print(guide_frame)

chart = pe.World(
    guide_frame,
    time='t',
    keys='id',
    GuideParams=pe.GuideParams(
        heading='heading',
        text='note',
        xlim=['xmin', 'xmax'],
        ylim=['ymin', 'ymax'],
        point=['px', 'py', 'plabel'],
    ),
    views=[
        pe.Points(
            data=guide_frame,
            x='x',
            y='y',
            TitleParams=pe.TitleParams(
                text='Position',
            ),
        ),
    ],
    columns=1,
)
