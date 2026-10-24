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

## Browser representation

Measured on 2026-10-24 in headless Edge, canvas, `animation: false`, explicit axes, the pinned ECharts 6.1.0 file. Wall clock is `setOption`. Heap is `performance.memory.usedJSHeapSize`. Two line series, columns `x`, `y`, and `z`. Category series data repeats the category labels. Value series data is `[x, y]` and `[x, z]`. `flat-plus-dataset` is those category series plus the same column dataset.

| n | Form | setOption ms | Heap bytes |
| ---: | --- | ---: | ---: |
| 6 | dataset, category | 34 | 6,209,362 |
| 6 | series data, category | 5 | 5,892,658 |
| 6 | dataset, value | 6 | 7,587,834 |
| 6 | point pairs, value | 6 | 7,382,358 |
| 20,000 | dataset, category | 58 | 16,839,133 |
| 20,000 | series data, category | 52 | 25,579,884 |
| 20,000 | dataset, value | 637 | 82,127,812 |
| 20,000 | point pairs, value | 607 | 177,224,510 |
| 20,000 | series data plus the same dataset | 51 | 185,376,446 |
| 100,000 | dataset, category | 193 | 239,505,555 |
| 100,000 | series data, category | 220 | 264,308,251 |
| 100,000 | dataset, value | 3,082 | 412,771,803 |
| 100,000 | point pairs, value | 3,050 | 848,062,194 |
| 100,000 | series data plus the same dataset | 268 | 905,479,974 |

Polyline vertex counts matched for the dataset and the series-data charts: 12 numbers at n = 6, 40,000 at n = 20,000, and 200,000 at n = 100,000. Series 0 category pixels matched at `[170, 258.1]` and `[670, 75.9]`. Series 0 value and point-pair pixels matched at `[220, 258.1]` and `[720, 75.9]`. A line series with neither `xAxis` nor `yAxis` throws in this ECharts build for a dataset and for `series.data`.

At 20,000 and 100,000 rows a category dataset is already as fast as category series data, and it uses less heap. Value-axis point pairs take about the same `setOption` time as the dataset and hold more memory. The renderer does not rewrite a dataset into series vectors or point pairs. A chart that encodes a column by name keeps the dataset, because that encoding is the chart.

One value-axis line, columns `x` and `y`, n = 100,000:

| Form | setOption ms | Heap bytes | `data.count()` |
| --- | ---: | ---: | ---: |
| dataset | 1,568 | 184,031,011 | |
| dataset, second run | 1,629 | 185,979,744 | 100,000 |
| `sampling: "lttb"` | 33 | 203,758,614 | |
| `sampling: "lttb"`, second run | 33 | 203,945,091 | 601 |
| `progressive: 400`, `progressiveThreshold: 3000` | 1,459 | 376,559,738 | |
| category dataset, one series | 144 | 401,447,566 | |

`sampling: "lttb"` builds a data model of 601 points. Tooltip, click, and `getData` then see that model. The first spiked observation survived in this fixture only because it sat on a sampled index. Progressive rendering did not shorten `setOption`. Sampling stays a chart-author choice. The widget does not add it.

The same session's series-data-plus-dataset chart held both models: 905,479,974 bytes and 268 ms at 100,000 category rows, against 264,308,251 bytes and 220 ms for the series data alone. Histogram, candlestick, graph, sankey, treemap, and sunburst series already carry their own `data` or `links`. On a replace render the browser now passes `setOption` a shallow copy that omits `dataset` when every series owns `data`, `nodes`, `links`, or `edges`, none encode a dimension by name, none set `datasetIndex` or `datasetId`, the dataset has no `transform`, `fromDatasetId`, or `fromTransformResult`, and `visualMap` is absent. The widget option object is unchanged, so the R object and the wire stay column datasets. Merge passes the option it received. A series that encodes a named column, including an uncertainty estimate beside custom series that already own rows, keeps the dataset.

The competitive catalog already marks WebGL, maps, word cloud, liquid fill, and an external geometry library as weak for this package's analytical charts. This change does not add D3, echarts-gl, or another series type. D3 is not a dependency. Native option fields, JavaScript callbacks, and the 17-digit wire stay in place.

The same headless Edge session then called the replace-path function on the real widget script. `gc()` ran before each `setOption`. Heap was read immediately after `setOption`, before `getOption()`. Category series already owned `y` and `z`.

| Call | setOption ms | Heap before | Heap after | `data.count()` | `getOption().dataset` |
| --- | ---: | ---: | ---: | ---: | --- |
| omit the dataset, 100,000 | 276 | 6,593,309 | 34,898,643 | 100,000 | absent |
| keep the dataset, 100,000 | 276 | 9,951,084 | 74,510,911 | 100,000 | present |
| named `encode`, n = 6 | 9 | 8,932,988 | 5,907,799 | 6 | present |

The copied option had no `dataset` property, the widget option still had its dataset, and the series array was the same reference. The named-encode option was returned unchanged. `setOption` time did not move. The unread dataset accounted for the extra heap after `gc()`.

## Supplied-frame update

Measured on 2026-10-24 in the same headless Edge session, canvas, `animation: false`, pinned ECharts 6.1.0. `gc()` ran before the timed call. One category line, id `estimate`. Dispose is `dispose`, `init`, and `setOption`. Reset is `setOption` with `notMerge: true` on the existing chart.

| n | Path | Milliseconds | Heap before | Heap after | `data.count()` | Same chart id |
| ---: | --- | ---: | ---: | ---: | ---: | --- |
| 20,000 | dispose and init | 48 | 7,179,072 | 16,498,494 | 20,000 | no |
| 20,000 | reset | 37 | 8,497,816 | 13,378,036 | 20,000 | yes |
| 100,000 | dispose and init | 151 | 17,238,782 | 49,415,009 | 100,000 | no |
| 100,000 | reset | 148 | 19,929,242 | 67,416,226 | 100,000 | yes |

Reset does not shorten the 100,000-row call. It keeps the chart instance, which is what a caller-supplied `universalTransition` needs. The higher heap after reset is the previous model still attached to that instance when the sample was taken.

A two-series chart then received one series. Ordinary merge left series ids `keep` and `drop`. `replaceMerge: ["series"]` left `keep` and `data.count()` 1. A following `notMerge: true` reset also left `keep` and one point. The renderer does not invent the missing series. D3 and echarts-gl were not loaded.

## Named custom series

Measured on 2026-10-24 in headless Edge, canvas, `animation: false`, pinned ECharts 6.1.0. `gc()` ran before each timed `setOption`. Paint time is the following `refreshImmediately`. `getOption()` stayed outside the timer.

`echarts.registerCustomSeries(name, renderItem)` stores a function. When `series.renderItem` is that string, ECharts calls the function. `params.itemPayload` is the series field `itemPayload`. The widget calls `registerCustomSeries` for every `controls.registerSeries` function before merge, reset, and init. A value that is not a function is skipped. Painter source is not evaluated.

A process scene registered `viProcess` and `viFlow`. The first frame supplied nodes `ingest` and `score` and the edge `ingest-score`. `itemPayload` arrived as `{lane: 8}` on the nodes and `{width: 2}` on the edge. The ingest anchor converted to `[180, 116]`. A `notMerge: true` reset on that chart supplied nodes `score` and `review` and the edge `review-score`. `ingest` was absent. The score anchor converted to `[450, 218]`. The chart id was unchanged. Resizing from 800 by 400 to 400 by 400 moved that anchor from `[450, 218]` to `[225, 218]`, and the node painter ran for both remaining nodes. `getOption().series[0].renderItem` stayed the string `viProcess`.

A series whose `renderItem` was the text of a function threw `r is not a function` while painting. That text did not run.

The second pass used one painter function, once by registered name and once inline. At 2,000 rectangles every glyph was painted. The pinned build's default `progressiveThreshold` is 3,000 and `progressive` is 400, so at 8,000 rectangles the first paint drew 400 and `data.count()` stayed 8,000.

| n | Form | setOption ms | Paint ms | Reset setOption ms | Reset paint ms | Dispose setOption ms | Drawn | Same chart id |
| ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 2,000 | registered name | 51 | 3 | 48 | 2 | 52 | 2,000 | yes |
| 2,000 | inline function | 51 | 3 | 46 | 2 | 49 | 2,000 | yes |
| 8,000 | registered name | 21 | 1 | 20 | <1 | 21 | 400 | yes |
| 8,000 | inline function | 21 | 1 | 20 | <1 | 21 | 400 | yes |

Heap around the 2,000-row registered reset was 6,400,029 bytes before init, 10,293,141 bytes before the reset, and 21,273,993 bytes after it. The registered name and the inline function take the same time. Reset keeps the chart id.

A caller-supplied `progressive: 0` painted every rectangle. The renderer leaves `progressive` to the chart author.

| n | setOption ms | Paint ms | Drawn | Heap before | Heap after |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 2,000 | 51 | 3 | 2,000 | 6,511,617 | 22,036,345 |
| 8,000 | 182 | 10 | 8,000 | 6,881,241 | 41,437,901 |

This scene uses the pinned canvas renderer. D3 and echarts-gl were not loaded. Supplied node and edge geometry, entity ids, and `itemPayload` are painted by the registered custom series. A 3D bundle remains a later pin.

## Supplied scene and composition

Measured on 2026-10-24 in headless Edge, canvas, pinned ECharts 6.1.0. `gc()` ran before each timed `setOption`. The timed scenes set `animation` false. A following `refreshImmediately` is reported separately. `getOption()` stayed outside the timer. One warmup scene of 200 nodes ran before the two recorded passes. The table is the second pass.

`vi_scene()` registers `vi.scene.node`, `vi.scene.edge`, `vi.scene.group`, and `vi.scene.note`. Positions, sizes, and ids are the caller's. An edge is clipped to the source and target rectangles. A group box is the padded member bounds or a supplied box. `update` is `"reset"`. `transition = TRUE` sets series `universalTransition` and `animation`. Visible text is an ordinal value dimension read with `api.ordinalRawValue`. This ECharts build does not put the data item name on custom-series `params`.

The witness scene supplied `ingest` at `(20, 30)` with fill `#c3107a`, `score` at `(60, 30)`, the edge `ingest-score`, group `pipeline`, and the note `Supplied`. On an 800 by 500 chart the score center converted to `[475.2, 262]`. A `notMerge: true` reset on that chart supplied `score` at `(70, 36)` and `review`, and omitted `ingest`. The score center converted to `[550.4, 219.2]`. The chart id was unchanged. Resizing to 400 by 500 moved that center to `[270.4, 219.2]`. That is the same data coordinate on the narrower plot: grid margins are 24 and the title uses the top 48. The five painters ran again. `getOption()` kept `renderItem` as the string `vi.scene.node`. The display list contained fills `#c3107a`, `#1f4e79`, `#f8fafc`, `#1e3a5f`, and `#334155`, and the texts `Ingest`, `Score`, `Pipeline`, and `Supplied`.

The timed scenes are grids of supplied nodes and the edges between consecutive ids. 200 nodes and 199 edges are 399 data items. 800 nodes and 799 edges are 1,599. Every `renderItem` ran. The display list is larger because each node also draws its label. `refreshImmediately` drew nothing further. `setOption` had already painted. The renderer does not set `progressive`.

| n | setOption ms | Refresh ms | Drawn in setOption | Display list | Data count | Reset setOption ms | Reset refresh ms | Dispose setOption ms | Same chart id |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 200 | 22.6 | 0.8 | 399 | 599 | 399 | 17.0 | 0.6 | 18.6 | yes |
| 800 | 62.6 | 2.4 | 1,599 | 2,399 | 1,599 | 54.6 | 2.0 | 50.9 | yes |

Heap for the 200-node reset was 6,882,071 bytes before init, 7,539,825 bytes before the reset, and 10,816,243 bytes after it. For 800 nodes those heaps were 7,018,553, 10,749,325, and 20,623,959. Reset keeps the chart id. The higher heap after reset is the previous model still attached.

`vi_tabs()` showed one bar chart and kept the other in the page with the HTML `hidden` attribute. Both charts received group `shared`. Before the click the visible chart was 734 pixels wide and the hidden chart's client width was 0. After the click the revealed chart was 734 pixels wide. D3 and echarts-gl were not loaded.

## Scene layout and connectors

Measured on 2026-10-24 in headless Edge, canvas, pinned ECharts 6.1.0. `gc()` ran before each timed `setOption`. Timed copies set `animation` false. `getOption()` stayed outside the timer.

`layout = "layered"` places every node from the supplied edges. Rank is the longest path. A cycle still receives a finite rank. Nodes in one rank keep group order, then id order. A group `parent` nests that box inside another group, and the layered box is recomputed from the placed members. A straight edge still meets the rectangle boundaries. `route = "orthogonal"` leaves the facing side and bends once. The painter draws an arrow at the target. A layered node that omits `width` grows with its label. Visible text stays an ordinal dimension. D3 was not added: this rank is a walk over the supplied edges, and the pin remains ECharts 6.1.0.

The witness is a scoring pipeline. `Prepare` and `Model` sit inside `Pipeline`. `Sources` and `Report` are peers. Frame 1 has Orders, Customers, Join, Clean, Score, and Dashboard. Frame 2 adds Review on the Score rank. On an 800 by 520 chart the Score center converted to `[534.9, 291.5]`. The reset moved it to `[534.9, 241.1]` and kept the chart id. Resizing to a chart width of 400 moved that center to `[263.1, 291.5]`, the same data coordinate on the narrower plot. The display list contained the full labels `Orders`, `Customers`, `Join`, `Clean`, `Score`, `Dashboard`, and `Review`, the group labels, the relationship labels `extract`, `fit`, `train`, `publish`, and `check`, and arrow polygons. Highlighting `Review` painted stroke `#b45309`. The reset `setOption` took 12.9 ms.

A layered chain of 200 nodes and 199 edges is 399 data items. `setOption` took 35.5 ms and the display list held 800 elements: each node draws a label and each edge draws a line plus an arrow. This is a different paint from the straight-line table above.

Twelve alternating resets of the two pipeline frames took 4.6 to 7.2 ms each. Heap after `gc()` moved from 6,144,531 bytes to 6,454,923 bytes. It did not double on each reset.

Two copies of that scene on one board, linked as `shared`, both highlighted Score after a click on the first chart. Each chart was 719 pixels wide and both reported group `shared`.
