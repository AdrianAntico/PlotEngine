# Agent usability and effectiveness

There is no MCP server, no `AGENTS.md`, and no skill directory in this commit. Discovery that the README documents is `pe.__all__` (318 names, 5,530 JSON characters) and `inspect.signature`. `Lines` has 164 parameters and a 6,154-character signature. Its docstring is 31,624 characters of repeated native-field text. `Update`’s signature is 8,066 characters. An internal `plotengine.discovery.capabilities("line")` still exists, is not in `__all__`, and returned 51 rows weighing 799,283 bytes. Agents should not call it. The README says the natural-language catalog is retired.

## Direct API tasks

All of these completed against the installed Python package. Invalid calls raised, and the next valid call recovered. Details are in `evidence/probes-python.json`.

| Task | Result |
| --- | --- |
| Grouped lines, journal theme, title | Series names Harbor and Market. Endpoint labels overlap (PE-END-01). |
| Unknown column, then the real column | `VI_MAPPING: missing columns ['missing']`, then a line chart. |
| Forest with signed zero, a 1 ulp float, and pi | All three values are in the option JSON. |
| Heatmap category order and a 40 by 40 grid | Categories stay in input order. 1,600 cells kept. Height stays unset so the container can size it. |
| Line style on the constructor and on `Update` | Same rule for both. |
| Display, `capture_size`, Save/Open | Heights 280 and 340 restored. Original charts stay 460. |
| Calendar `cellSize` | Stored. Pixels unchanged (PE-CAL-01). |
| Pie toolbox | `saveAsImage`, `dataView`, `restore`. No stack. |
| Unknown theme, null, log axis, irregular date strings | Unknown theme refused. Null and `-0.0` stay in the dataset. Log is an axis type and does not rewrite the data. Date strings are categories. |
| Bar category order | Dataset source remains West, East, North. |
| Signed zero Save/Open | Sign bit preserved. |

R repeated the line-style, pie, heatmap cell count, and calendar storage checks (`evidence/probes-r.json`). R’s missing-column message does not name the column (PE-ERR-01).

## What this does not measure

No language model was run. Token use of a model, recovery by a model, and tool-call counts of a model were not observed. The signature sizes above are the context a model would ingest if it followed the README and printed `inspect.signature(pe.Lines)`.

`inst/AGENT_EFFECTIVENESS.md` reports three tasks on much older commits (`10b762b6` then `dab3e220`). First-construction success stayed 2/3. The file says the sample does not establish product-ready acceptance. That statement is accurate, and this review does not promote it. The same file’s `vi_discover` recipe is PE-AGENT-01.

## Performance sample (Python only)

| Work | Time | Size |
| --- | ---: | ---: |
| 20,000-point line, construct | 0.18 s | 20,000 rows kept |
| That chart, `to_html` | 0.03 s | 1.88 MB |
| 80×80 heatmap, construct | 0.18 s | 6,400 cells |
| Display of 6 small lines, `to_html` | 0.01 s | 1.45 MB |
| 20 `Update` title edits | 0.10 s | |
| Save / Open of the last chart | 0.01 s / 0.04 s | 14,007 bytes |

A one-chart inline page is 1.38 MB and a two-chart Display page is 1.39 MB, so the ECharts bundle is not copied per panel. Shared JS assets on disk: `echarts.min.js` 1.12 MB, `echarts-gl.min.js` 640 KB, `plotengine.js` 147 KB, `vi-resize.js` 17 KB. R was not timed. Older benchmark JSON under `validation/performance-visual-10` belongs to other commits and was not rerun.
