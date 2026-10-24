test_that("reset and replaceMerge extend controls without a new contract version", {
  defaults <- vi_controls()
  expect_identical(defaults$version, "0.1.1")
  expect_identical(defaults$update, "replace")
  expect_null(defaults$replace_merge)

  reset <- vi_controls(update = "reset", replace_merge = "series")
  expect_identical(reset$update, "reset")
  expect_identical(reset$replace_merge, list("series"))

  several <- vi_controls(update = "merge", replace_merge = c("series", "xAxis"))
  expect_identical(several$replace_merge, list("series", "xAxis"))
  widget <- vi_render(list(series = list(list(type = "line", data = list(1)))))
  framed <- vi_render(
    vi_chart(
      list(series = list(list(type = "line", id = "estimate", data = list(1)))),
      several
    )
  )
  expect_identical(widget$x$controls$update, "replace")
  expect_null(widget$x$controls$replaceMerge)
  expect_identical(framed$x$controls$update, "merge")
  expect_identical(framed$x$controls$replaceMerge, list("series", "xAxis"))

  expect_error(vi_controls(update = "play"), "replace")
  expect_error(vi_controls(replace_merge = character()), "replace_merge")
  expect_error(vi_controls(replace_merge = c("series", "series")), "more than once")
  expect_error(vi_controls(replace_merge = list("series", "")), "non-empty")
  expect_error(vi_controls(replace_merge = 1), "replace_merge")

  script <- paste(readLines(
    system.file("htmlwidgets/visualizationintelligence.js", package = "VisualizationIntelligence"),
    warn = FALSE
  ), collapse = "\n")
  expect_match(script, "mode === \"reset\"", fixed = TRUE)
  expect_match(script, "replaceMerge", fixed = TRUE)
  expect_match(script, "clientWidth", fixed = TRUE)
  expect_match(script, "notMerge: false", fixed = TRUE)
  expect_match(script, "notMerge: true", fixed = TRUE)
  expect_no_match(script, "eval(", fixed = TRUE)
  expect_no_match(script, "d3.", fixed = TRUE)
  expect_no_match(script, "echarts-gl", fixed = TRUE)

  contract <- paste(readLines(
    system.file("CONTRACT.md", package = "VisualizationIntelligence"),
    warn = FALSE
  ), collapse = "\n")
  expect_match(contract, "does not fill absent entities", fixed = TRUE)
  expect_match(contract, "The package does not load D3", fixed = TRUE)
})
