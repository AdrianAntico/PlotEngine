test_that("replace rendering omits an unread dataset and leaves the option in place", {
  node <- Sys.which("node")
  expect_true(nzchar(node), "Node is required for the display-option check")
  script <- paste(readLines(
    system.file("htmlwidgets/plotengine.js", package = "PlotEngine"),
    warn = FALSE
  ), collapse = "\n")
  # Both the ordinary first paint and the deferred dense line use the
  # same replace-mode projection. Check the full path through both branches.
  expect_match(script, "var full=shownOption((x && x.option) || {}, controls, true);", fixed = TRUE)
  expect_match(script, "&& lineLayout(full);", fixed = TRUE)
  expect_match(script, "chart.setOption(layout || full, {notMerge: true})", fixed = TRUE)
  expect_match(script, "try { paintDenseDataset(full); }", fixed = TRUE)
  expect_match(script, "chart.setOption(shownOption((x && x.option) || {}, controls, false), mergeUpdate(controls))", fixed = TRUE)
  expect_match(script, "notMerge: false", fixed = TRUE)
  expect_no_match(script, "eval(", fixed = TRUE)
  start_mark <- "/* vi-display-start */"
  end_mark <- "/* vi-display-end */"
  start <- regexpr(start_mark, script, fixed = TRUE)
  end <- regexpr(end_mark, script, fixed = TRUE)
  expect_true(start > 0)
  expect_true(end > start)
  body <- substring(script, start + nchar(start_mark), end - 1L)
  contract <- paste(readLines(
    system.file("CONTRACT.md", package = "PlotEngine"),
    warn = FALSE
  ), collapse = "\n")
  expect_match(contract, "shallow copy that omits `dataset`", fixed = TRUE)
  expect_match(contract, "Merge does not omit `dataset`", fixed = TRUE)

  directory <- tempfile("vi-display-")
  dir.create(directory)
  program <- file.path(directory, "display.js")
  writeLines(c(
    "\"use strict\";",
    body,
    "const assert = require('assert');",
    "const dataset = { source: { x: [1], y: [2] } };",
    "const named = { dataset: dataset, series: [{ type: 'line', encode: { x: 'x', y: 'y' } }] };",
    "assert.strictEqual(displayOption(named), named);",
    "const series = [{ type: 'custom', data: [[1, 2]], encode: { x: [0], y: [1] } }];",
    "const custom = { dataset: dataset, series: series, title: { text: 'h' } };",
    "const customOut = displayOption(custom);",
    "assert.strictEqual(Object.prototype.hasOwnProperty.call(customOut, 'dataset'), false);",
    "assert.strictEqual(customOut.series, series);",
    "assert.strictEqual(customOut.title, custom.title);",
    "assert.strictEqual(custom.dataset, dataset);",
    "const transformed = { dataset: { source: [], transform: { type: 'filter' } }, series: [{ type: 'line', data: [1] }] };",
    "assert.strictEqual(displayOption(transformed), transformed);",
    "const fromId = { dataset: { fromDatasetId: 'raw' }, series: [{ type: 'line', data: [1] }] };",
    "assert.strictEqual(displayOption(fromId), fromId);",
    "const fromResult = { dataset: { fromTransformResult: 0 }, series: [{ data: [1] }] };",
    "assert.strictEqual(displayOption(fromResult), fromResult);",
    "const indexed = { dataset: dataset, series: [{ type: 'line', data: [1], datasetIndex: 0 }] };",
    "assert.strictEqual(displayOption(indexed), indexed);",
    "const identified = { dataset: dataset, series: [{ data: [1], datasetId: 'raw' }] };",
    "assert.strictEqual(displayOption(identified), identified);",
    "const bare = { series: [{ type: 'line', data: [1] }] };",
    "assert.strictEqual(displayOption(bare), bare);",
    "assert.strictEqual(displayOption(null), null);",
    "const mapped = { dataset: dataset, visualMap: { dimension: 2 }, series: [{ type: 'heatmap', data: [[0, 0, 1]] }] };",
    "assert.strictEqual(displayOption(mapped), mapped);",
    "const mixed = { dataset: dataset, series: [{ type: 'custom', data: [[1]] }, { type: 'line', encode: { y: 'y' } }] };",
    "assert.strictEqual(displayOption(mixed), mixed);",
    "const nodes = [{ name: 'a' }];",
    "const links = [{ source: 'a', target: 'a' }];",
    "const graphSeries = [{ type: 'graph', data: nodes, links: links }];",
    "const graph = { dataset: dataset, series: graphSeries };",
    "const graphOut = displayOption(graph);",
    "assert.strictEqual(Object.prototype.hasOwnProperty.call(graphOut, 'dataset'), false);",
    "assert.strictEqual(graphOut.series, graphSeries);",
    "assert.strictEqual(graph.dataset, dataset);",
    "const edges = { dataset: dataset, series: [{ type: 'graph', edges: [{ source: 0, target: 1 }] }] };",
    "assert.strictEqual(Object.prototype.hasOwnProperty.call(displayOption(edges), 'dataset'), false);",
    "const empty = { dataset: dataset, series: [{ type: 'line', data: [] }] };",
    "assert.strictEqual(Object.prototype.hasOwnProperty.call(displayOption(empty), 'dataset'), false);",
    "const textual = { dataset: dataset, series: [{ type: 'line', data: [1], encode: { tooltip: ['y'] } }] };",
    "assert.strictEqual(displayOption(textual), textual);",
    "const pipeline = { dataset: [{ source: { x: [1] } }, { fromDatasetId: 'raw' }], series: [{ data: [1] }] };",
    "assert.strictEqual(displayOption(pipeline), pipeline);",
    "const odd = { dataset: 'raw', series: [{ data: [1] }] };",
    "assert.strictEqual(displayOption(odd), odd);",
    "const absent = { dataset: dataset };",
    "assert.strictEqual(displayOption(absent), absent);",
    "process.stdout.write('ok');"
  ), program)
  out <- system2(node, program, stdout = TRUE, stderr = TRUE)
  status <- attr(out, "status")
  expect_true(is.null(status) || identical(status, 0L))
  expect_identical(paste(out, collapse = ""), "ok")
})
