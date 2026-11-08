import polars as pl
import plotengine as pe
tree = pl.DataFrame({
    "id": ["root", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "root", "root", "drinks", "drinks", "food", "food"],
    "value": [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
    "label": ["Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch"],
})
print(tree)
chart = pe.Sunburst(
    data=tree,
    roots=['root'],
    label='label',
    theme='nocturne',
)

import inspect
print(inspect.signature(pe.Sunburst))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleParams=pe.TitleParams(text='Rings', TextStyleParams=pe.TextStyleParams(fontSize=24)),
    TooltipParams=pe.TooltipParams(confine=True),
    SeriesParams=pe.SeriesParams(center=['50%', '60%'], radius=['12%', '64%']),
)
