import polars as pl

import plotengine as pe

states = pl.DataFrame(
    {
        'id': ['a', 'b', 'c', 'd'],
        'label': ['Arrive', 'Queue', 'Serve', 'Leave'],
    },
)

trans = pl.DataFrame(
    {
        'source': ['a', 'b', 'c', 'b', 'c'],
        'target': ['b', 'c', 'd', 'b', 'b'],
        'value': [8.0, 6.0, 5.0, 2.0, 1.0],
    },
)

print(states)

print(trans)

import tempfile

from pathlib import Path

chart = pe.Transitions(
    states,
    trans,
    value='value',
    TitleParams=pe.TitleParams(
        text='States',
    ),
)

folder = Path(
    tempfile.mkdtemp(),
)

pe.Save(
    chart,
    folder / 'states.json',
)

chart = pe.Open(
    folder / 'states.json',
)
