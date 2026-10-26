axis_of <- function(z) if (is.null(names(z))) z[[1L]] else z

test_that("default bar readings stay short while supplied values stay exact", {
  d <- data.frame(item = c("x1", "y1"), loading = c(0.6994252916263269, 1.001234567))
  chart <- vi_bar(d, "item", "loading", tooltip_digits = 6L)
  o <- vi_plot_option(chart)
  widget <- vi_widget(chart)
  expect_identical(widget$x$option$dataset$source$loading, d$loading)
  expect_true(isTRUE(attr(widget$x$option$series[[1]]$label$formatter, "vi_columns_safe")))
  expect_equal(chart$prepared$data$loading, d$loading)
  expect_s3_class(o$series[[1]]$label$formatter, "JS_EVAL")
  expect_match(as.character(o$series[[1]]$label$formatter), "toPrecision", fixed = TRUE)
  expect_match(as.character(o$series[[1]]$labelLayout), "hideOverlap", fixed = TRUE)
  expect_match(as.character(o$series[[1]]$labelLayout), "shiftY", fixed = TRUE)
  expect_identical(o$series[[1]]$label$textBorderWidth, 3)
  expect_identical(axis_of(o$yAxis)$boundaryGap, list(0, 0.18))
  expect_true(is.numeric(o$grid$top) && o$grid$top >= 64)
  expect_match(as.character(o$tooltip$valueFormatter), "maximumFractionDigits:6", fixed = TRUE)
  kept_chart <- vi_bar(
    d, "item", "loading",
    series_options = list(label = list(formatter = htmlwidgets::JS("function(p){return 'KEEP';}")))
  )
  kept <- vi_plot_option(kept_chart)
  expect_match(as.character(kept$series[[1]]$label$formatter), "KEEP", fixed = TRUE)
  kept_rows <- vapply(vi_widget(kept_chart)$x$option$dataset$source, function(row) row$loading, numeric(1))
  expect_equal(kept_rows, d$loading)
  expect_false(vi_plot_option(vi_bar(d, "item", "loading", labels = FALSE))$series[[1]]$label$show)
  capped <- vi_plot_option(vi_bar(d, "item", "loading", y_max = 2))
  expect_null(axis_of(capped$yAxis)$boundaryGap)
  named <- data.frame(item = c("A", "B"), loading = c(1, 2), id = c("aa", "bb"))
  labeled <- vi_plot_option(vi_bar(named, "item", "loading", label_by = "id"))
  expect_true(is.null(labeled$series[[1]]$label$formatter) || !grepl("toPrecision", as.character(labeled$series[[1]]$label$formatter), fixed = TRUE))
})

test_that("semantic styles change presentation and keep scientific encodings", {
  d <- data.frame(item = c("A", "B"), reading = c(0.25, 0.75))
  scientific_chart <- vi_design_apply(vi_bar(d, "item", "reading"), vi_design(style = "scientific", colors = "#1d4e89"))
  scientific <- vi_plot_option(scientific_chart)
  expect_identical(axis_of(scientific$yAxis)$splitLine$lineStyle$type, "solid")
  expect_identical(scientific$series[[1]]$itemStyle$borderRadius, c(0, 0, 0, 0))
  expect_match(as.character(scientific$series[[1]]$label$formatter), "toPrecision", fixed = TRUE)
  expect_identical(scientific$series[[1]]$label$textBorderWidth, 3)
  expect_true(is.numeric(scientific$grid$top) && scientific$grid$top >= 64)
  expect_equal(scientific_chart$prepared$data$reading, d$reading)
  minimal <- vi_plot_option(vi_design_apply(vi_bar(d, "item", "reading"), vi_design(style = "minimal")))
  expect_false(isTRUE(axis_of(minimal$yAxis)$splitLine$show))
  nodes <- list(
    list(id = "A", label = "Need", fill = "#1d4e89"),
    list(id = "B", label = "Repair", fill = "#c4962c")
  )
  scene <- vi_design_apply(
    vi_scene(nodes, list(list(id = "ab", source = "A", target = "B", label = "REALIZES"))),
    vi_design(mode = "dark", colors = "#38bdf8")
  )
  node_series <- scene$option$series[[which(vapply(scene$option$series, function(s) identical(s$id, "vi-scene-nodes"), logical(1)))]]
  expect_identical(vapply(node_series$data, function(r) r$itemStyle$color, ""), c("#1d4e89", "#c4962c"))
  expect_identical(vapply(node_series$data, function(r) r$viLabelInk, ""), c("#f8fafc", "#14253d"))
})

test_that("scene ink and relationship lanes follow the supplied geometry", {
  gold <- vi_scene(list(list(id = "G", x = 0, y = 0, width = 20, height = 10, label = "Qualified", fill = "#c4962c")))
  node <- gold$option$series[[which(vapply(gold$option$series, function(s) identical(s$id, "vi-scene-nodes"), logical(1)))]]$data[[1]]
  expect_identical(node$viLabelInk, "#14253d")
  navy <- vi_scene(list(list(id = "N", x = 0, y = 0, width = 20, height = 10, label = "Need", fill = "#1d4e89")))
  navy_node <- navy$option$series[[which(vapply(navy$option$series, function(s) identical(s$id, "vi-scene-nodes"), logical(1)))]]$data[[1]]
  expect_identical(navy_node$viLabelInk, "#f8fafc")
  locked <- vi_scene(
    list(list(id = "G", x = 0, y = 0, width = 20, height = 10, label = "Qualified", fill = "#c4962c")),
    style = list(label_color = "#ff00aa")
  )
  locked_node <- locked$option$series[[which(vapply(locked$option$series, function(s) identical(s$id, "vi-scene-nodes"), logical(1)))]]$data[[1]]
  expect_null(locked_node$viLabelInk)
  fan <- vi_scene(
    list(
      list(id = "A", x = 0, y = 0, width = 8, height = 8),
      list(id = "B", x = 0, y = 30, width = 8, height = 8),
      list(id = "C", x = 0, y = 60, width = 8, height = 8),
      list(id = "D", x = 40, y = 30, width = 8, height = 8)
    ),
    edges = list(
      list(id = "one", source = "A", target = "D", label = "NECESSARY_FOR"),
      list(id = "two", source = "B", target = "D", label = "REALIZES"),
      list(id = "three", source = "C", target = "D", label = "REPAIRS")
    )
  )
  lanes <- vapply(fan$option$series[[which(vapply(fan$option$series, function(s) identical(s$id, "vi-scene-edges"), logical(1)))]]$data, function(item) item$viLabelLane, numeric(1))
  expect_equal(lanes, c(-1, 0, 1))
  painter <- fan$controls$register_series[[which(vapply(fan$controls$register_series, function(s) identical(s$name, "vi.scene.edge"), logical(1)))]]$render
  expect_match(as.character(painter), "pitch", fixed = TRUE)
  note <- vi_scene(
    list(list(id = "A", x = 0, y = 0, width = 8, height = 8, label = "A")),
    annotations = list(list(id = "n", text = "Clipped note", x = 0, y = 0))
  )
  note_painter <- note$controls$register_series[[which(vapply(note$controls$register_series, function(s) identical(s$name, "vi.scene.note"), logical(1)))]]$render
  expect_match(as.character(note_painter), "chartW", fixed = TRUE)
})

test_that("heatmap cell readings keep the supplied cell and a contrast halo", {
  d <- data.frame(x = c("A", "B"), y = c("C", "C"), value = c(0.6994252916263269, 2))
  o <- vi_plot_option(vi_heatmap(d, "x", "y", "value", colors = c("#e7eef8", "#1d4e89")))
  expect_equal(o$series[[1]]$data[[1]][[3]], d$value[[1]])
  expect_true(o$series[[1]]$label$show)
  expect_match(as.character(o$series[[1]]$label$formatter), "toPrecision", fixed = TRUE)
  scale <- if (is.null(names(o$visualMap))) o$visualMap[[1L]] else o$visualMap
  expect_identical(scale$inRange$color, c("#e7eef8", "#1d4e89"))
  quiet <- vi_plot_option(vi_heatmap(d, "x", "y", "value", labels = FALSE))
  expect_false(quiet$series[[1]]$label$show)
  expect_null(quiet$series[[1]]$label$formatter)
})
