import polars as pl
import plotengine as pe
states = pl.DataFrame({"id": ["a", "b", "c", "d"], "label": ["Arrive", "Queue", "Serve", "Leave"]})
trans = pl.DataFrame({"source": ["a", "b", "c", "b", "c"], "target": ["b", "c", "d", "b", "b"], "value": [8.0, 6.0, 5.0, 2.0, 1.0]})
print(states)
print(trans)
chart = pe.Transitions(
    data=states,
    transitions=trans,
    value='value',
    theme='copper',
)

import inspect
print(inspect.signature(pe.Transitions))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleStyle=pe.TitleStyle(
        text='States',
        fontSize=24,
    ),
    TooltipStyle=pe.TooltipStyle(confine=True),
)
