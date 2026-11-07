hierarchy <- function(ids, parents, values, label = NULL) {
  frame <- data.frame(id = ids, parent = parents, value = values, stringsAsFactors = FALSE)
  if (!is.null(label)) frame$label <- label
  vi_prepare_hierarchy(frame, roots = ids[is.na(parents)], additive = TRUE)
}

branch <- function() {
  hierarchy(c("root", "a", "b"), c(NA, "root", "root"), c(10, 4, 6))
}

node_values <- function(nodes) {
  out <- list()
  walk <- function(nodes) {
    if (!is.list(nodes) || !length(nodes)) return()
    named <- !is.null(names(nodes)) && any(names(nodes) %in% c("id", "name", "value", "children"))
    if (named) {
      out[[length(out) + 1L]] <<- list(id = nodes$id, name = nodes$name, value = nodes$value)
      if (is.list(nodes$children)) walk(nodes$children)
      return()
    }
    for (node in nodes) walk(node)
  }
  walk(nodes)
  out
}

test_that("treemap and sunburst keep supplied identities, order, zeros, and refusals", {
  prepared <- branch()
  for (build in list(vi_treemap, vi_sunburst)) {
    option <- vi_plot_option(build(prepared))
    series <- option$series[[1]]
    nodes <- node_values(series$data)
    expect_identical(vapply(nodes, `[[`, "", "id"), c("root", "a", "b"))
    expect_identical(vapply(nodes, `[[`, 0, "value"), c(10, 4, 6))
    expect_identical(vapply(series$data[[1]]$children, `[[`, "", "id"), c("a", "b"))
    expect_null(series$sort)
    expect_false(grepl("\\{d\\}", series$label$formatter))
    expect_false(grepl("\\{d\\}", option$tooltip$formatter))
    expect_identical(option$tooltip$formatter, "{b}: {c}")
    expect_false(isTRUE(option$aria$decal$show))
    expect_true(isTRUE(option$tooltip$confine))
  }
  zero <- hierarchy(c("root", "kept", "empty"), c(NA, "root", "root"), c(5, 5, 0))
  treemap <- vi_plot_option(vi_treemap(zero))$series[[1]]
  expect_identical(treemap$data[[1]]$children[[2]]$value, 0)
  expect_identical(treemap$visibleMin, 0)
  expect_identical(treemap$childrenVisibleMin, 0)
  expect_identical(treemap$nodeClick, "zoomToNode")
  sun <- vi_plot_option(vi_sunburst(zero))$series[[1]]
  expect_identical(sun$data[[1]]$children[[2]]$value, 0)
  expect_identical(sun$nodeClick, "rootToNode")
  remainder <- hierarchy(c("root", "a", "b"), c(NA, "root", "root"), c(10, 3, 2))
  kids <- vi_plot_option(vi_treemap(remainder))$series[[1]]$data[[1]]$children
  expect_identical(length(kids), 2L)
  gap_option <- vi_plot_option(vi_treemap(remainder))$series[[1]]
  expect_identical(gap_option$upperLabel$formatter, "{b}")
  expect_identical(length(gap_option$data[[1]]$children), 2L)
  expect_false(isTRUE(gap_option$data[[1]]$label$show))
  named <- vi_plot_option(vi_treemap(branch()))$series[[1]]$upperLabel$formatter
  expect_identical(named, "{b}")
  kept_label <- vi_plot_option(vi_treemap(remainder, series_options = list(upperLabel = list(formatter = "name"))))$series[[1]]
  expect_identical(kept_label$upperLabel$formatter, "name")
  expect_identical(kept_label$data[[1]]$value, 10)
  expect_error(
    vi_prepare_hierarchy(
      data.frame(id = c("root", "a"), parent = c(NA, "root"), value = c(4, NA)),
      roots = "root", additive = TRUE
    ),
    class = "vi_data_error"
  )
})

test_that("branch color stays on the third treemap level and sunburst inherits by depth", {
  prepared <- branch()
  palette <- c("red", "blue")
  treemap <- vi_plot_option(vi_treemap(prepared, theme = vi_theme(palette = palette)))$series[[1]]
  expect_identical(treemap$levels[[1]][["color"]], palette)
  expect_identical(treemap$levels[[2]][["color"]], palette)
  expect_identical(treemap$levels[[3]][["color"]], palette)
  expect_identical(treemap$levels[[2]]$itemStyle$borderWidth, 2)
  expect_null(treemap$label$backgroundColor)
  expect_identical(treemap$label$textBorderColor,"#ffffff")
  expect_identical(treemap$label$textBorderWidth,3)
  expect_identical(treemap$label$formatter, "{b}\n{c}")
  sun <- vi_plot_option(vi_sunburst(prepared, theme = vi_theme(palette = palette)))$series[[1]]
  expect_null(sun$levels[[1]][["color"]])
  expect_identical(sun$levels[[2]][["color"]], palette)
  expect_null(sun$levels[[3]][["color"]])
  expect_false(is.null(sun$levels[[4]][["colorSaturation"]]))
  roots <- hierarchy(c("east", "west", "east-a"), c(NA, NA, "east"), c(4, 6, 4))
  many <- vi_plot_option(vi_sunburst(roots, theme = vi_theme(palette = palette)))$series[[1]]
  expect_identical(many$levels[[1]][["color"]], palette)
  expect_null(many$levels[[2]][["color"]])
})

test_that("explicit hierarchy presentation survives the theme and a later design", {
  prepared <- branch()
  levels <- list(list(color = c("gold", "navy")))
  native <- vi_treemap(prepared, series_options = list(levels = levels, label = list(fontSize = 20, formatter = "{b}")))
  shown <- vi_plot_option(native)$series[[1]]
  expect_identical(shown$levels, levels)
  expect_identical(shown$label$fontSize, 20)
  expect_identical(shown$label$formatter, "{b}")
  painted <- vi_design_apply(native, "nocturne")
  again <- vi_plot_option(painted)$series[[1]]
  expect_identical(again$levels, levels)
  expect_identical(again$data[[1]]$value, 10)
  kept <- vi_treemap(prepared, options = list(
    aria = list(enabled = TRUE, decal = list(show = TRUE)),
    media = list(list(query = list(maxWidth = 900), option = list(title = list(text = "Kept"))))
  ))
  option <- vi_plot_option(kept)
  expect_true(isTRUE(option$aria$decal$show))
  expect_identical(length(option$media), 1L)
  expect_identical(option$media[[1]]$query$maxWidth, 900)
})

test_that("design paint uses solid branch colors, paper gaps, and a narrow subtitle", {
  prepared <- branch()
  for (theme in c("studio", "nocturne", "editorial", "aurora", "copper", "ink")) {
    chart <- vi_design_apply(vi_treemap(prepared, title = "Supplied hierarchy"), theme)
    option <- vi_plot_option(chart)
    series <- option$series[[1]]
    expect_true(is.character(option$color[[1]]))
    expect_false(is.list(option$color[[1]]))
    expect_true(is.character(series$levels[[3]][["color"]]))
    expect_false(is.list(series$levels[[3]][["color"]][[1]]))
    expect_identical(series$levels[[2]]$itemStyle$borderColor, option$backgroundColor)
    expect_identical(series$itemStyle$borderColor, option$backgroundColor)
    expect_false(isTRUE(option$aria$decal$show))
    expect_null(series$sort)
    expect_identical(series$data[[1]]$children[[1]]$value, 4)
    narrow <- Filter(function(media) identical(media$query$maxWidth, 420), option$media)
    expect_true(length(narrow) >= 1L)
    expect_identical(narrow[[length(narrow)]]$option$title$subtextStyle$width, 240)
  }
  sun <- vi_plot_option(vi_design_apply(vi_sunburst(prepared, title = "Supplied rings"), "aurora"))
  expect_true(is.character(sun$color[[1]]))
  expect_false(is.list(sun$color[[1]]))
  expect_identical(sun$series[[1]]$levels[[2]]$itemStyle$borderColor, sun$backgroundColor)
  expect_identical(sun$series[[1]]$nodeClick, "rootToNode")
  expect_null(sun$series[[1]]$sort)
  kids <- sun$series[[1]]$data[[1]]$children
  expect_false(identical(kids[[1]]$itemStyle$color, kids[[2]]$itemStyle$color))
  expect_identical(kids[[1]]$value, 4)
})

test_that("sunburst paint follows the palette and keeps the parent hue", {
  palette <- c("#1d4e89", "#e07a2f")
  sun <- vi_plot_option(vi_sunburst(branch(), theme = vi_theme(palette = palette)))$series[[1]]
  root <- sun$data[[1]]
  expect_identical(root$value, 10)
  expect_identical(root$children[[1]]$itemStyle$color, "#1d4e89")
  expect_identical(root$children[[2]]$itemStyle$color, "#e07a2f")
  expect_false(identical(root$itemStyle$color, root$children[[1]]$itemStyle$color))
  expect_identical(root$children[[1]]$value, 4)
  deep <- hierarchy(
    c("root", "left", "right", "left-a", "left-b"),
    c(NA, "root", "root", "left", "left"),
    c(10, 6, 4, 2, 4)
  )
  painted <- vi_plot_option(vi_sunburst(deep, theme = vi_theme(palette = palette)))$series[[1]]
  left <- painted$data[[1]]$children[[1]]
  kid <- left$children[[1]]
  expect_identical(left$itemStyle$color, "#1d4e89")
  expect_identical(kid$value, 2)
  expect_false(identical(kid$itemStyle$color, left$children[[2]]$itemStyle$color))
  hue <- function(color) grDevices::rgb2hsv(grDevices::col2rgb(color))[1, 1]
  gap <- abs(hue(left$itemStyle$color) - hue(kid$itemStyle$color))
  expect_lt(min(gap, 1 - gap), 0.08)
  roots <- hierarchy(c("east", "west", "east-a"), c(NA, NA, "east"), c(4, 6, 4))
  many <- vi_plot_option(vi_sunburst(roots, theme = vi_theme(palette = palette)))$series[[1]]
  expect_identical(many$data[[1]]$itemStyle$color, "#1d4e89")
  expect_identical(many$data[[2]]$itemStyle$color, "#e07a2f")
  expect_identical(many$data[[1]]$children[[1]]$value, 4)
  levels <- list(list(color = c("gold", "navy")))
  native <- vi_plot_option(vi_sunburst(branch(), series_options = list(levels = levels)))$series[[1]]
  expect_identical(native$levels, levels)
  expect_null(native$data[[1]]$itemStyle$color)
  expect_null(native$data[[1]]$children[[1]]$itemStyle$color)
  flat <- vi_plot_option(vi_sunburst(branch(), series_options = list(itemStyle = list(color = "#112233"))))$series[[1]]
  expect_identical(flat$itemStyle$color, "#112233")
  expect_null(flat$data[[1]]$children[[1]]$itemStyle$color)
  expect_identical(flat$data[[1]]$value, 10)
})

test_that("a dense hierarchy steps type down and a saved chart reopens", {
  ids <- c("root", paste0("n", seq_len(60)))
  parents <- c(NA, rep("root", 60))
  values <- c(60, rep(1, 60))
  prepared <- hierarchy(ids, parents, values)
  treemap <- vi_plot_option(vi_treemap(prepared))$series[[1]]
  expect_identical(treemap$label$fontSize, 10)
  expect_identical(treemap$label$formatter, "{b}\n{c}")
  sun <- vi_plot_option(vi_sunburst(prepared))$series[[1]]
  expect_identical(sun$label$fontSize, 10)
  expect_identical(sun$label$formatter, "{b}")
  expect_identical(sun$label$minAngle, 14)
  expect_identical(length(sun$data[[1]]$children), 60L)
  chart <- vi_treemap(branch(), title = "Supplied hierarchy")
  path <- tempfile(fileext = ".rds")
  vi_save(chart, path)
  opened <- vi_open(path)
  unlink(path)
  expect_identical(vi_plot_option(opened)$series[[1]]$data[[1]]$value, 10)
  expect_identical(
    vapply(vi_plot_option(opened)$series[[1]]$data[[1]]$children, `[[`, "", "id"),
    c("a", "b")
  )
})
