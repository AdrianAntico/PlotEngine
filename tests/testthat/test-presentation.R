bar_option <- function(title) {
  list(
    title = list(text = title),
    xAxis = list(type = "category", data = list("Jan", "Feb")),
    yAxis = list(type = "value"),
    series = list(list(type = "bar", data = c(1, 2)))
  )
}

test_that("connect and update extend controls without a new contract version", {
  defaults <- vi_controls()
  expect_identical(defaults$version, "0.1.1")
  expect_false(defaults$connect)
  expect_identical(defaults$update, "replace")
  expect_null(defaults$group)

  linked <- vi_controls(group = "pair", connect = TRUE, update = "merge")
  expect_identical(linked$version, "0.1.1")
  expect_true(linked$connect)
  expect_identical(linked$group, "pair")
  expect_identical(linked$update, "merge")

  widget <- vi_render(vi_chart(bar_option("Wire"), linked))
  expect_true(widget$x$controls$connect)
  expect_identical(widget$x$controls$update, "merge")
  expect_identical(widget$x$controls$group, "pair")
  expect_null(widget$x$option$on)

  plain <- vi_render(bar_option("Plain"))
  expect_false(plain$x$controls$connect)
  expect_identical(plain$x$controls$update, "replace")

  expect_error(vi_controls(connect = TRUE), "group")
  expect_error(vi_controls(connect = "yes"), "TRUE")
  expect_error(vi_controls(update = "patch"), "replace")
})

test_that("the widget script resizes, links, and merges without evaluating option strings", {
  script <- paste(readLines(
    system.file("htmlwidgets/visualizationintelligence.js", package = "VisualizationIntelligence"),
    warn = FALSE
  ), collapse = "\n")
  expect_match(script, "ResizeObserver", fixed = TRUE)
  expect_match(script, "echarts.connect", fixed = TRUE)
  expect_match(script, "notMerge: false", fixed = TRUE)
  expect_match(script, "notMerge: true", fixed = TRUE)
  expect_no_match(script, "eval(", fixed = TRUE)
  expect_null(attr(htmlwidgets:::toJSON, "vi_wrapped", exact = TRUE))
})

test_that("a placed board links copies and leaves the caller widget unchanged", {
  left <- vi_render(bar_option("Left"), width = 640, height = 400, elementId = "left-chart")
  right <- vi_render(bar_option("Right"), width = 320, height = 200, elementId = "right-chart")
  owned <- vi_render(
    vi_chart(bar_option("Owned"), vi_controls(group = "owned")),
    elementId = "owned-chart"
  )
  board <- vi_board(
    list(
      vi_panel(left, row = 1L, col = 1L, rowspan = 2L, height = "520px"),
      vi_panel(right, row = 1L, col = 2L, height = "250px"),
      vi_panel(bar_option("Lower"), row = 2L, col = 2L, height = "250px")
    ),
    link = "board-link"
  )
  expect_s3_class(board, "vi_board")
  expect_identical(board$version, "0.2.0")
  expect_identical(board$contract, "visualizationintelligence.board")
  expect_identical(board$mode, "placed")
  expect_identical(board$columns, 2L)
  expect_identical(board$link, "board-link")
  expect_null(left$x$controls$group)
  expect_false(left$x$controls$connect)
  expect_identical(left$width, 640)
  expect_identical(owned$x$controls$group, "owned")
  groups <- vapply(board$panels, function(panel) panel$widget$x$controls$group, character(1))
  expect_identical(groups, rep("board-link", 3L))
  expect_true(all(vapply(board$panels, function(panel) isTRUE(panel$widget$x$controls$connect), logical(1))))
  expect_identical(board$panels[[1]]$widget$width, "100%")
  expect_identical(board$panels[[1]]$widget$height, "100%")
  expect_false(isTRUE(board$panels[[1]]$widget$sizingPolicy$browser$fill))
  expect_identical(board$panels[[1]]$rowspan, 2L)
  expect_error(
    vi_board(list(vi_panel(left), vi_panel(owned)), link = "board-link"),
    "owned"
  )
  expect_identical(owned$x$controls$group, "owned")
  same <- vi_board(list(vi_panel(owned)), link = "owned")
  expect_true(same$panels[[1]]$widget$x$controls$connect)
  expect_identical(owned$x$controls$connect, FALSE)
})

test_that("board placement rejects overlap, mixed flow, and data frames", {
  chart <- bar_option("Cell")
  expect_error(
    vi_board(list(
      vi_panel(chart, row = 1, col = 1, colspan = 2),
      vi_panel(chart, row = 1, col = 2)
    )),
    "overlap"
  )
  expect_error(
    vi_board(list(vi_panel(chart), vi_panel(chart, row = 1, col = 1))),
    "every panel"
  )
  expect_error(vi_board(list(vi_panel(chart, colspan = 2))), "rowspan 1")
  expect_error(vi_panel(chart, row = 1), "both")
  expect_error(vi_panel(data.frame(x = 1)), "data frame")
  expect_error(vi_board(data.frame(x = 1)), "nonempty list")
  expect_error(
    vi_board(list(
      vi_panel(chart, row = 1, col = 1, colspan = 2)
    ), columns = 1),
    "columns"
  )
  flowing <- vi_board(list(chart, chart), columns = 3L, min_column = "240px", gap = "12px")
  expect_identical(flowing$mode, "auto")
  expect_identical(flowing$columns, 3L)
  expect_identical(flowing$min_column, "240px")
  counted <- vi_board_html(flowing)
  expect_s3_class(counted, "shiny.tag.list")
})

test_that("board HTML uses a container query and keeps each option", {
  board <- vi_board(list(
    vi_panel(bar_option("Main"), row = 1, col = 1, colspan = 2, height = "480px"),
    vi_panel(
      vi_chart(bar_option("Side"), vi_controls(renderer = "svg", theme = "dark")),
      row = 2, col = 1
    )
  ), link = "layout")
  directory <- tempfile("vi-board-html")
  dir.create(directory)
  path <- file.path(directory, "index.html")
  htmltools::save_html(vi_board_html(board), file = path)
  html <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  expect_match(html, "container-type:inline-size", fixed = TRUE)
  expect_match(html, "@container vi-board (max-width:720px)", fixed = TRUE)
  expect_match(html, "grid-column:1 / span 2;", fixed = TRUE)
  expect_match(html, "data-vi-board=\"0.2.0\"", fixed = TRUE)
  expect_match(html, "data-vi-board-mode=\"placed\"", fixed = TRUE)
  expect_match(html, "visualizationintelligence.js", fixed = TRUE)
  expect_match(html, "echarts.min.js", fixed = TRUE)
  expect_false(grepl("https?://", html))
  expect_identical(board$panels[[2]]$widget$x$controls$renderer, "svg")
  expect_identical(board$panels[[2]]$widget$x$controls$theme, "dark")
  expect_identical(board$panels[[1]]$widget$x$option$title$text, "Main")
  unlink(directory, recursive = TRUE)
})

test_that("a prepared visualization can sit on a board", {
  prepared <- vi_prepare_data(data.frame(month = c("Jan", "Feb"), rain = c(10, 3)))
  chart <- vi_plot(prepared, "month", "rain", type = "bar", title = "Supplied rain")
  expect_s3_class(chart, "vi_visualization")
  board <- vi_board(list(vi_panel(chart, height = "360px")), link = "prepared")
  expect_identical(board$panels[[1]]$widget$x$controls$group, "prepared")
  expect_true(board$panels[[1]]$widget$x$controls$connect)
  expect_null(chart$specification$controls$group)
})

test_that("board spacing stays on the element and as.tags renders the grid", {
  tight <- vi_board(list(bar_option("Tight")), gap = "4px", min_column = "200px")
  wide <- vi_board(list(bar_option("Wide")), gap = "32px", min_column = "360px", columns = 2L)
  directory <- tempfile("vi-board-pair")
  dir.create(directory)
  path <- file.path(directory, "index.html")
  htmltools::save_html(htmltools::tagList(tight, wide), file = path)
  html <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  expect_match(html, "gap:4px", fixed = TRUE)
  expect_match(html, "gap:32px", fixed = TRUE)
  expect_match(html, "--vi-min-column:200px", fixed = TRUE)
  expect_match(html, "--vi-min-column:360px", fixed = TRUE)
  expect_false(grepl("\\.vi-board\\{[^}]*4px", html))
  expect_false(grepl("\\.vi-board\\{[^}]*32px", html))
  expect_match(html, "vi-board-frame", fixed = TRUE)
  expect_no_match(html, "visualizationintelligence.board", fixed = TRUE)
  tags <- htmltools::as.tags(tight)
  expect_s3_class(tags, "shiny.tag.list")
  expect_match(as.character(tags), "vi-board-frame", fixed = TRUE)
  unlink(directory, recursive = TRUE)
  if (requireNamespace("knitr", quietly = TRUE)) {
    printed <- knitr::knit_print(tight)
    expect_s3_class(printed, "knit_asis")
  }
})
