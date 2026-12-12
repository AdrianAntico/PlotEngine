> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Configuration basis 1.0.0

Atomic configuration rules for PlotEngine. R reads these tables with data.table. Python reads the same files with Polars. Regenerate them with `dev/tools/build_config_basis.py` from `inst/schema/echarts-option-6.1.0.json`. Do not hand-edit the generated rows.

Each chart family has its own `parameters.csv`. `common/parameters.csv` holds the ECharts option surface. `vi/parameters.csv` holds shared high-level arguments. A parameter that applies to more than one family is listed once and linked from `applicability.csv`.

Cells are atomic. A parameter with several accepted types has one row per type in `types.csv`. A parameter with several allowed values has one row per value in `allowed_values.csv`. A comparison between two parameters is one row in `constraints.csv`. Scientific observations are not stored here.

Public discovery:

- R: `vi_config_parameters()`, `vi_config_parameter()`, `vi_config_inspect()`, `vi_config_diagnose()`
- Python: `config_parameters()`, `config_parameter()`, `config_inspect()`, `config_diagnose()`

Ordinary construction joins the parameters the caller supplied. Trusted defaults and generated presentation are merged without a schema walk. A supplied theme object is diagnosed the same way: its option, and its axis and series roles wrapped as one axis and one series. `vi_resolve_config()` remains the on-demand full schema diagnostic.

A native property that is absent from these tables is unverified. Construction keeps that property unchanged and does not treat the omission as invalid. `allow_unknown` does not change that result. High-level constructor arguments that are not in the function signature are still refused. `vi_config_validate(allow_unknown = FALSE)` remains the strict on-demand schema check.

Known nested properties are registered, including children recovered from option objects that the compiled schema had collapsed to an open value, and the nested keys of each concrete series type. A key that is still absent, including an option added by a newer ECharts build, stays unverified and is passed through.

Two checks happen before the join, because they classify the supplied value rather than a rule row: hostile host values, and one finite scan of a supplied configuration number or configuration array. `series.data` and `dataset.source` are opaque leaves. Their cells are not scanned, and a missing or non-finite observation is not a configuration error. Renderer compatibility for those values is the representation policy (`vi_representation_policy()` / `representation_policy()`), enforced when the value is transmitted. `vi_data_checks()` names which checks VI keeps and which belong upstream. High-level constraints such as heatmap palette length stay with the argument checks that already refuse them. Native minimum/maximum comparisons run in the relational diagnose.

R installs these tables with the package (`system.file("config/basis")`). The Python wheel build copies this same directory into the package, so an installed wheel does not read a development checkout. A source checkout still reads this directory directly.
