import polars as pl

import plotengine as pe

chord_nodes = pl.DataFrame(
    {
        'id': ['Harbor', 'Market', 'Garden'],
        'label': ['Harbor', 'Market', 'Garden'],
    },
)

chord_edges = pl.DataFrame(
    {
        'edge': ['hm-a', 'hm-b', 'mg', 'gh'],
        'source': ['Harbor', 'Harbor', 'Market', 'Garden'],
        'target': ['Market', 'Market', 'Garden', 'Harbor'],
        'value': [12.0, 4.0, 9.0, 7.0],
    },
)

print(chord_nodes)

print(chord_edges)

chart = pe.Chord(
    chord_nodes,
    chord_edges.rename(
        {'edge': 'id'},
    ),
    TitleParams=pe.TitleParams(
        text='Exchanges',
    ),
)
