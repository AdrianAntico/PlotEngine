# PlotEngine for Python

PlotEngine compiles supplied Polars data into interactive ECharts and ECharts-GL visualizations. No R service, Shiny session or R package is required by the Python runtime.

This is the replacement public API. Use the [main README](https://github.com/AdrianAntico/PlotEngine#readme) for installed visual examples and the [API reference](https://github.com/AdrianAntico/PlotEngine/blob/main/API.md) for explicit configuration signatures and language differences. Historical API names are not part of the replacement public surface.

## Install and create

From this repository:

```sh
python -m pip install ./python
```

```python
import polars as pl
import plotengine as pe

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
})
print(data)

chart = pe.Lines(
    data,
    x="Month",
    y=["Revenue", "Forecast"],
)
chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target="Forecast",
        LineStyleParams=pe.LineStyleParams(width=4),
    ),
)
pe.Save(chart, "revenue.json")
reopened = pe.Open("revenue.json")
pe.Export(reopened, "revenue.html")
```

The observations above are illustrative supplied values, not an estimated forecast. Nocturne is the first-call default. Use `theme="studio"` for a light canvas, or derive a portable `Theme` value using the same typed configuration vocabulary. Native names remain canonical; Python reserved keywords alone gain a trailing underscore, such as `global_`.

## Compose and inspect

Use `Display([chart, other], columns=2)` for an automatic grid. Named charts support asymmetric and nested placement. `Update(..., view=...)` targets a panel without replacing unaffected charts. `World` binds supplied scientific states; it does not estimate or interpolate new results. `Live` connects the existing retained chart to the native browser lifecycle; `wait_painted` observes genuine native completion.

Use `inspect.signature(pe.Lines)`, `help(pe.TitleParams)` and the typed nested constructors for discoverable customization. Copy a typed parameter name and call that same name, recursively: `Grid3DParams=pe.Grid3DParams(ViewControlParams=pe.ViewControlParams(alpha=32, beta=35, distance=260))`. For heading width/overflow use `TitleParams=pe.TitleParams(TextStyleParams=pe.TextStyleParams(width=180, overflow="truncate"))`; its native title context validates applicability. [Theme examples](../THEMES.md) demonstrate inspection, inheritance, portable save and reuse.

From the repository, optional integrations can be installed with `python -m pip install "./python[pandas]"` or `python -m pip install "./python[notebook]"`. The core tabular runtime is Polars. Safe data-only export and interactive callback-bearing options have different contracts; saved files never grant JavaScript execution permission.

Typed parameters and constructors share their PascalCase `Params` names recursively. Chart construction stays at the top level. Other configuration uses the matching helper, including `TitleParams=pe.TitleParams(text="Revenue")`. JavaScript fields use explicit JS-suffixed arguments and still require Trust. See the [typed vocabulary](../docs/PARAMS-REFERENCE.md) and [source capability matrix](../docs/AUTOPLOTS-CAPABILITY-COVERAGE.md).
