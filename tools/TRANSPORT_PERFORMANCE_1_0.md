# VisualizationIntelligence R-to-JavaScript performance 1.0

Measured on 2026-10-24 from configuration commit `a5dfc1b552cd0550983d9ebe75fd6f3bb3948156`. No renderer or data-layer code changed. A trial rewrite of the renderer's non-finite walk was slower than the current walk and was not installed.

Pull request 12 stays at `a5dfc1b`. Dots owns `R/payload.R`, `R/data_*.R`, and payload preparation. Those files were not edited.

## What was timed

Equivalent line charts, columns `x` and `y`, both numeric, `n` in {1,000, 10,000, 100,000}. R 4.5.2. Fresh-process rows are one run. The staged rows at 1,000 are the median of 3, and at 10,000 the median of 2.

| Path | Package | Data shape that reached JSON |
| --- | --- | --- |
| VI payload | VisualizationIntelligence 0.3.0, ECharts `6.1.0` file SHA-256 `126ba5a6cf814a91bb1c93274ef7aeef4a0889f74d4bf423feb6204ec2efbd57` | `vi_payload` turns the frame into a list of row objects `{x, y}` |
| VI columns | same renderer, option passed straight to `vi_render` | `dataset.source` is `{x: number[], y: number[]}` |
| echarts4r 0.5.0 | vendored ECharts 6.0.0 | `series.data` is a list of `{value: [x, y]}` |
| echarty 1.7.3 | same 6.0.0 bytes as echarts4r | `dataset.source` is a list of row arrays `[x, y]` |
| Browser | headless Edge, canvas, the pinned 6.1.0 file | the JSON above, plus a category-axis series vector and a two-series pair |

`htmlwidgets:::toJSON(htmlwidgets:::createPayload(widget))` is the wire. VI passes `digits = 17`. The other wrappers use htmlwidgets' default digits.

## Where the time goes at 100,000 rows

Staged parts for the VI payload path:

| Step | Seconds | Owner |
| --- | ---: | --- |
| `vi_table_to_dataset` | 1.20 | Data preparation |
| `vi_reject_nonfinite` on those rows | 0.39 | Renderer |
| `htmlwidgets` `toJSON` of the widget | 18.03 | Serialization of the row lists |
| Browser `JSON.parse` | 0.018 | JavaScript |
| Browser `echarts.init` + `setOption` | 1.29 | ECharts |

Fresh R process, build plus wire, 100,000 rows:

| Path | Seconds | Peak Ncells Mb | Peak Vcells Mb | Wire bytes | R object bytes |
| --- | ---: | ---: | ---: | ---: | ---: |
| VI row payload | 20.86 | 123.9 | 38.0 | 3,430,135 | 47,208,224 |
| VI column option | 0.19 | 34.5 | 30.4 | 2,430,147 | 1,608,624 |
| echarts4r | 12.94 | 141.2 | 47.4 | 3,433,888 | 36,828,888 |
| echarty | 19.47 | 116.2 | 38.2 | 2,433,965 | 18,409,424 |

Library baseline before the data existed: VI Ncells 22.7 Mb / Vcells 5.3 Mb, echarts4r 38.3 / 9.0, echarty 30.3 / 7.2. Peak is `gc()` max used in that fresh process and includes the finished object.

VI's row payload is slower than echarts4r (20.9s against 12.9s) and about the same as echarty (19.5s). The column option through the same `vi_render` and the same 17-digit wire is 0.19s. The renderer is not adding a cost on top of jsonlite: `jsonlite::toJSON` of the row object list was 20.28s, and the widget wire was 18.03s.

## Scaling of the JSON step

Median seconds and wire or JSON bytes.

| n | VI row wire | VI column wire | echarts4r wire | echarty wire | Column `toJSON` | Series vector `toJSON` |
| ---: | --- | --- | --- | --- | --- | --- |
| 1,000 | 0.17s, 33,037 B | <0.01s, 23,049 B | 0.11s, 32,838 B | 0.16s, 22,915 B | <0.01s, 22,798 B | <0.01s, 24,884 B |
| 10,000 | 1.78s, 338,089 B | 0.01s, 238,101 B | 1.14s, 332,836 B | 1.73s, 232,913 B | <0.01s, 237,850 B | 0.025s, 257,936 B |
| 100,000 | 18.03s, 3,430,135 B | 0.15s, 2,430,147 B | 11.90s, 3,433,888 B | 20.07s, 2,433,965 B | 0.14s, 2,429,896 B | 0.33s, 2,629,981 B |

Values under 0.01s are the resolution of `proc.time` on this machine.

Row-object preparation (`vi_table_to_dataset`) was 0.02s, 0.14s, and 1.20s. The non-finite walk was ~0s, 0.03s, and 0.39s. A `.subset2` rewrite of that walk measured 0.01s, 0.055s, and 0.52s, so it was not installed.

## Dataset reuse and incremental updates

Two numeric series, 100,000 rows, `jsonlite` at 17 digits:

| Shape | Seconds | Bytes |
| --- | ---: | ---: |
| One shared row-object source, two series | 27.17 | 5,406,136 |
| One shared column source, two series | 0.22 | 4,006,154 |
| Two copied lists of `[x, y]` pairs | 36.16 | 4,994,945 |

Browser, pinned ECharts 6.1.0, canvas, headless Edge, wall clock. `clear` is `chart.clear()` plus `setOption`. `dispose` is `dispose`, `init`, and `setOption`. `merge` is a second `setOption` with `notMerge: false`.

| JSON | Parse ms | First setOption ms | Clear ms | Dispose ms | Merge ms | Heap bytes after init |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Row objects, 20,000 | 4 | 320 | 231 | 236 | 196 | 73,477,086 |
| Row arrays, 20,000 | 2 | 250 | 242 | 211 | 195 | 81,847,700 |
| Columns, 20,000 | 1 | 258 | 239 | 238 | 223 | 74,349,438 |
| Series vector, 20,000 | 6 | 49 | 31 | 27 | 36 | 20,009,986 |
| Row objects, 100,000 | 18 | 1,292 | 1,166 | 1,160 | 1,643 | 334,685,779 |
| Row arrays, 100,000 | 10 | 1,221 | 1,184 | 1,065 | 1,450 | 357,525,281 |
| Columns, 100,000 | 5 | 1,154 | 1,078 | 1,086 | 1,437 | 333,510,672 |
| Series vector, 100,000 | 37 | 262 | 172 | 173 | 208 | 65,119,863 |
| Shared column dataset, two series, 100,000 | 8 | 2,575 | 2,114 | 2,219 | 2,906 | 648,441,666 |
| Two series vectors, 100,000 | 39 | 403 | 322 | 299 | 411 | 75,676,217 |

`appendData` of 1,000 numbers returned in 0–2 ms on every page. That call was not followed by `getOption()`, because copying a 100,000-point option would have dominated the timer. It is not evidence that a dataset source grew.

## What the split says

The slow VI path is the list of row objects. Building it is about 1.2s at 100,000 rows. Serializing it is about 18s. Both echarts4r and echarty pay the same kind of list walk. echarts4r is faster because each point is one length-2 numeric vector, `{value: [x, y]}`, rather than two named length-1 cells. echarty stores row arrays and serializes in about 20s.

The same renderer serializes a column `dataset.source` in 0.15s and keeps an R object of 1.6 MB instead of 45 MB. Browser parse of that JSON is 5 ms. ECharts then spends about 1.15s and about 334 MB on the column dataset, against 1.29s and 335 MB on the row-object dataset. After the JSON exists, row versus column is not the browser cost. The dataset model is. A series vector, with no dataset, was 0.26s and 65 MB.

Sharing one column dataset across two series is the cheap R encoding (0.22s). In this Edge session the shared dataset was heavier inside ECharts than two series vectors (2.6s and 648 MB against 0.40s and 76 MB).

Replacing a live chart by disposing it cost the same as `chart.clear()` plus `setOption`, because both paths call `setOption` on the full option. The current renderer already does the dispose on `update = "replace"`. Changing that would not move these numbers.

A 1,000-row object list serialized in 0.17s. Resending all 100,000 row objects is the 18s step. An incremental wire helps only when the caller sends the new rows rather than the whole option. The widget already passes the option it is given to `setOption`.

## Renderer decision

No patch. The trial non-finite walk was slower. Rewriting a native option into series vectors before `setOption` would change dataset transforms, `encode`, and tooltip fields. The 17-digit wire stays. `htmlwidgets:::toJSON` stays unhooked. JavaScript callbacks stay on `x$controls` and are not evaluated from option strings.

## What would show a gain

Keep the comparison frame: `x = 1..n`, `y = x/7 + 0.1`, `n = 100000`, one line series.

- A data-layer change that leaves `dataset.source` as numeric columns should bring the VI wire from about 21s and a 45 MB row object to about 0.2s and a 1.6 MB object, with the wire still at 17 digits. Browser `setOption` of that dataset stays about 1.1s until the chart stops using a dataset.
- A chart that puts `y` in `series.data` and does not build a dataset should reach the series-vector browser time, about 0.26s and 65 MB heap in this session. That is a different option, so it belongs with the chart constructor, and dataset transforms would no longer apply.
- Verify an incremental update by sending 1,000 new rows and checking the displayed series length, rather than by timing `appendData` alone.

## Limits of this session

One machine. One fresh process per end-to-end row. Headless Edge canvas, not SVG and not a manual browser. Heap is `performance.memory.usedJSHeapSize` after the first `setOption`, with `gc` exposed, so it is a sample rather than a trace peak. Category labels in the series-vector JSON are the decimal strings of `x`, which is why that file is larger than the numeric column file. The series-vector browser time still includes those labels.

## Column transport

`vi_payload()` on a `data.frame` or `data.table` now builds `dataset.source` as a named list of column arrays. A one-value column is a one-element list, so htmlwidgets leaves it as a JSON array. A source the caller already built as a list is attached unchanged. `vi_resolve_config()` seals a length-one keyed column after validation, on the copied option. Series data the caller already placed on the series stays there. The widget script is unchanged.

Same frame as the table above, `x = 1..n`, `y = x/7 + 0.1`, one line series, fresh R 4.5.2 process, `vi_render(list(series = list(list(type = "line"))), vi_payload(frame))`, then `htmlwidgets:::toJSON(htmlwidgets:::createPayload(widget))`. Baseline before the frame: Ncells 22.7 Mb, Vcells 5.3 Mb.

| n | Seconds | Peak Ncells Mb | Peak Vcells Mb | Wire bytes | R object bytes |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1,000 | <0.01 | 23.9 | 6.0 | 23,049 | 17,096 |
| 10,000 | 0.02 | 24.9 | 8.1 | 238,101 | 161,096 |
| 100,000 | 0.17 | 34.5 | 30.5 | 2,430,147 | 1,601,096 |

The 100,000-row row-object path in the table above was 20.86s, peak Ncells 123.9 Mb, peak Vcells 38.0 Mb, wire 3,430,135 bytes, object 47,208,224 bytes. The column payload matches the earlier column-option wire of 2,430,147 bytes. Values and order of `x` and `y` matched the frame. Installed tests: 115 tests, 0 failures, 1030 expectations.
