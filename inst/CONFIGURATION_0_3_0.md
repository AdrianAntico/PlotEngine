> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Configuration contract 0.3.0

This layer resolves a native Apache ECharts option. It does not create charts,
prepare data, or change the renderer. Codex chart constructors stay as they are.
Call `vi_resolve_config()` and pass `result$option` to `vi_chart()` or `vi_render()`.

The payload contract remains `0.1.1`. This document is configuration contract
`plotengine.config` version `0.3.0`.

## Precedence

Highest first:

1. `clear` paths, then `vi_clear()` inside a layer.
2. The user option, including explicit NULL.
3. `vi_series_override()` patches.
4. Chart-family settings.
5. Reusable fragments, earlier before later.
6. Theme, child over parent.
7. `vi_presentation_defaults()`, unless `defaults = FALSE`.

An absent path may be filled by a lower layer. A present NULL is JSON null and
is not filled. `vi_clear()` and `clear` remove the key after lower layers have
been applied. A clear path that also has a user value conflicts. With
`on_conflict = "refuse"` the resolver stops. With `"report"` the clear wins and
the report records the conflict.

Two reusable fragments, or two series overrides, that set one path to different
values also conflict. The earlier value is kept in report mode. Theme and family
inheritance are ordered: the child replaces the parent and is not a peer conflict.

`vi_replace(value)` stores that value without merging a lower object or component
into it.

## Series and components

Series and other ECharts component arrays merge by 0-based index. A higher
layer that supplies the array sets its length. Within reusable fragments, or
within series overrides, a shorter later array keeps earlier elements it does
not mention. A later `vi_replace()` of one of those elements conflicts when
the stored element differs, and the earlier element stays. A later
`vi_clear()` or `vi_null()` of a parent conflicts when that same layer already
owns the parent or a child, and the earlier subtree stays. A higher layer may
still clear or replace it. Value arrays, including `data` and `color`, are
replaced as a whole. A series override selects a series by 0-based index,
`name`, or `id`. It does not create a series. It honors `vi_clear()`,
`vi_null()`, and `vi_replace()`. A user value on the same series path wins,
and the report lists that as displaced rather than as a conflict. Several
indexed `clear` paths are resolved against the original indexes. An unindexed
component path such as `series.name` removes that field on the first element
only. A `clear` path that removes nothing is left off the cleared list.
`vi_null()` or `NULL` inside a component array stores JSON null at that index
and does not shift the later elements. A named empty list, such as
`structure(list(), names = character(0))`, is an ECharts object. An empty
series-override list changes nothing. `by = "index"` requires one nonnegative
integer that fits in R's integer type. An empty `series` or `reusable` list
means there are none.

`vi_config_theme(axis=, series=)` and the axis and series parts of a Codex
`vi_theme()` object are role patches. They are applied to axis components and
series that the resolved option contains. They are not root keys.

Built-in families are `cartesian`, `pie`, `polar`, `scatter`, and `heatmap`.
They set presentation only. `pie` clears a cartesian grid inherited from defaults.

## Validation

`inst/schema/echarts-option-6.1.0.json` is generated from the ECharts 6.1.0
TypeScript option declarations by `dev/tools/extract_echarts_option_schema.py`.
`vi_config_keys()` lists known keys. Unknown root and component keys are invalid
unless `allow_unknown = TRUE`, which reports them and keeps them. A known
numeric or other primitive field still rejects an object under either policy.
A field declared as number or string accepts either. A field declared as a
primitive or an object accepts that object. Selector fields typed as an ECharts
model-finder index, id, or name accept the declared scalar and the declared
array. `list(0L)` and `vi_array(0L)` stay JSON arrays. A scalar `0L` stays a
JSON scalar. Indexes stay as supplied. A series `xAxisIndex` or `yAxisIndex`
stays a single number. A `number[][]` value, such as `geo.boundingCoords` or
lines `coords`, is a list of numeric vectors. A flat numeric vector is not
that shape. `colorLayer` is `ZRColor[][]`: a list of color rows. A flat color
vector, one color string, and one gradient are not that shape. A root `color`
vector and a gradient `backgroundColor` stay valid. An array of option objects,
such as `dataset.transform`, rejects a numeric vector. `dataset.dimensions`
accepts dimension names and dimension objects, including a mixture of the two.
`dataset.source` accepts an array of row objects, an array of row arrays, a
named list of column arrays, a numeric array, and the original item array. A
keyed column of one value is resolved as a one-element list after validation,
so the wire stays a JSON array. A longer column stays the supplied vector.
Row objects, row arrays, a numeric array, and an original item array stay as
supplied. A bare string is not a source. A source cell is a string, a number, null, or
`NA`. A cell that is an object is invalid. `Inf`, `-Inf`, and `NaN` inside a
source are invalid. Row order, names, integers, and missing values stay as
supplied. A known series `type` is checked against that series. Keys that belong to another series are invalid.
`Inf`, `-Inf`, and `NaN` are invalid, including inside an index array or a
nested coordinate row. `NA` stays allowed. Data frames, factors, matrices, and integer64 are refused.
`htmlwidgets::JS()` is accepted where the schema allows a callback. The
renderer still transmits finite doubles at 17 significant digits and is not hooked.

## Defaults

`vi_presentation_defaults()` sets a palette, type, axis ink, legend, tooltip,
grid spacing, a short animation, and `aria.decal`. It does not set series data,
axis domains, statistical marks, or a contrast audit. Codex chooses whether a
public constructor calls the resolver.

## Integration

```r
resolved <- vi_resolve_config(
  family = "cartesian",
  theme = vi_theme("midnight"),
  reusable = vi_config_reuse("quiet-axes", list(xAxis = list(axisTick = list(show = FALSE)))),
  series = vi_series_override("Actual", list(itemStyle = list(color = "#b33d53"))),
  user = option
)
vi_render(resolved$option)
resolved$report$conflicts
resolved$report$invalid
```

Installed examples: `system.file("examples", "configuration-0.3.0.R", package = "PlotEngine")`.
