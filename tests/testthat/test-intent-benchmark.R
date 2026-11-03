# Original 15 prompts from the 130d3d3 discovery CSV. First card only.

test_that("the original 15 intents rank the declared card first", {
  expected <- c(
    "bar chart of revenue by month" = "echarts.bar",
    "line and bar on two axes" = "compose.mixed_axes",
    "forest plot of effect sizes with confidence intervals" = "analytical.effect_intervals",
    "3d surface" = "echarts.surface",
    "sankey flow between stages" = "echarts.sankey",
    "animate supplied frames over time" = "compose.timeline",
    "linked charts that highlight together" = "interaction.linked",
    "save chart as editable file and reopen" = "workflow.editable_archive",
    "uncertainty band around forecast" = "compose.interval_band",
    "heatmap of correlation matrix" = "echarts.heatmap",
    "process diagram with nodes and arrows" = "echarts.custom",
    "dark theme report" = "config.theme",
    "transition matrix between states" = "echarts.graph",
    "distribution histogram" = "analytical.histogram",
    "box plot by group" = "echarts.boxplot"
  )
  ids <- vapply(names(expected), function(prompt) {
    vi_discover(prompt, limit = 1L)[[1L]]$id
  }, character(1))
  expect_identical(unname(ids), unname(expected))
})

test_that("corrected cards name the callable and the link contract", {
  mixed <- vi_discover("line and bar on two axes", limit = 1L)[[1L]]
  expect_match(mixed$workflow$r, "Bars(data, x, y, layers=list(vi_layer(other, type=\"line\", axis=1L)))", fixed = TRUE)

  linked <- vi_discover("linked charts that highlight together", limit = 1L)[[1L]]
  expect_match(linked$workflow$r, "Display(chart_a, chart_b, link=\"shared-group\", link_mode=\"selection\")", fixed = TRUE)
  expect_match(linked$workflow$limits, "link=TRUE is refused", fixed = TRUE)
  expect_false(grepl("link=TRUE", linked$workflow$r, fixed = TRUE))

  graph <- vi_discover("transition matrix between states", limit = 1L)[[1L]]
  expect_match(graph$workflow$r, "Transitions(states, transitions); TransitionGraph(states, transitions)", fixed = TRUE)

  boxes <- vi_discover("box plot by group", limit = 1L)[[1L]]
  expect_identical(boxes$constructors[[1L]]$name, "Boxes")
  expect_identical(boxes$constructors[[1L]]$call, "Boxes(data, label, lower, q1, median, q3, upper, group=group)")
  expect_match(boxes$workflow$r, "group=group", fixed = TRUE)

  world <- vi_discover("world board of supplied charts", limit = 1L)[[1L]]
  expect_identical(world$id, "compose.timeline")
  expect_true("vi_world" %in% unlist(world$public_api$r))
  expect_false("World" %in% unlist(world$public_api$r))
})

# Novel prompts recovered from VI_FINAL_INDEPENDENT_EVAL_1_0, checkpoint 2.

test_that("novel intents rank the public card first", {
  expected <- c(
    "candlestick" = "echarts.candlestick",
    "calendar" = "echarts.calendar",
    "treemap" = "echarts.treemap",
    "network" = "echarts.graph",
    "gauge" = "echarts.gauge",
    "funnel" = "echarts.funnel",
    "radar" = "echarts.radar",
    "facets" = "compose.facets",
    "donut" = "echarts.pie",
    "kaplan meier survival curve" = "analytical.event_time",
    "control chart with limits" = "echarts.line",
    "compare many numeric columns" = "echarts.parallel",
    "correlation with trend" = "echarts.scatter"
  )
  ids <- vapply(names(expected), function(prompt) {
    vi_discover(prompt, limit = 1L)[[1L]]$id
  }, character(1))
  expect_identical(unname(ids), unname(expected))
})

test_that("map and word cloud stay undiscoverable when unimplemented", {
  expect_length(vi_discover("word cloud", limit = 1L), 0L)
  expect_length(vi_discover("map", limit = 1L), 0L)
})
