pair_px <- function(text) {
  parts <- strsplit(text, ",", fixed = TRUE)[[1]]
  as.integer(vapply(parts, function(part) sub("^\\D*(\\d+).*", "\\1", part), ""))
}

focusable <- function(handles) {
  Filter(function(handle) handle$tabIndex >= 0 && !identical(handle$ariaHidden, "true") && !isTRUE(handle$hidden), handles)
}

test_that("focusable resize separators expose values and clear aria-required-attr", {
  chrome <- "/usr/bin/google-chrome-stable"
  if (!file.exists(chrome)) chrome <- Sys.which("google-chrome")
  if (!nzchar(chrome) && .Platform$OS.type == "windows") {
    chrome <- file.path(Sys.getenv("ProgramFiles"), "Google/Chrome/Application/chrome.exe")
  }
  node <- Sys.which("node")
  npm <- Sys.which("npm")
  skip_if(!nzchar(chrome) || !file.exists(chrome) || !nzchar(node) || !nzchar(npm), "chrome and node are required")
  d <- data.table::data.table(month = c("Jan", "Feb"), amount = c(1, 2))
  chart <- Lines(d, x = "month", y = "amount", width = 640, height = 400, TitleParams = TitleParams(text = "Hosted"))
  board <- Display(list(
    Lines(d, x = "month", y = "amount", TitleParams = TitleParams(text = "Left")),
    Bars(d, x = "month", y = "amount", TitleParams = TitleParams(text = "Right"))
  ), columns = 2L, titles = c("Left", "Right"))
  tabs <- Display(list(
    Lines(d, x = "month", y = "amount", TitleParams = TitleParams(text = "One")),
    Lines(d, x = "month", y = "amount", TitleParams = TitleParams(text = "Two"))
  ), kind = "tabs", titles = c("One", "Two"), height = 400)
  sections <- Display(list(
    Lines(d, x = "month", y = "amount", width = 640, height = 400, TitleParams = TitleParams(text = "Section"))
  ), kind = "sections", titles = "Section", height = 400)
  chart_index <- Export(chart, tempfile("pe-sep-chart-"))$index
  board_index <- Export(board, tempfile("pe-sep-board-"))$index
  tabs_index <- Export(tabs, tempfile("pe-sep-tabs-"))$index
  sections_index <- Export(sections, tempfile("pe-sep-sections-"))$index
  expect_match(paste(readLines(board_index, warn = FALSE), collapse = "\n"), "vi-layout-grid", fixed = TRUE)

  grid <- tempfile("pe-sep-grid-")
  dir.create(grid)
  installed <- system.file("htmlwidgets/lib/vi-live/vi-resize.js", package = "PlotEngine")
  expect_true(file.copy(installed, file.path(grid, "vi-resize.js")))
  writeLines(c(
    "<!doctype html><html lang='en'><head><meta charset='utf-8'><title>grid</title></head><body>",
    "<div class='vi-layout-grid' id='board' style='display:grid;position:relative;width:818px;grid-template-columns:320px 480px;grid-template-rows:300px;column-gap:18px;row-gap:18px'>",
    "<section data-vi-panel='view_1'><div class='plotengine' role='img' aria-label='Left'></div></section>",
    "<section data-vi-panel='view_2'><div class='plotengine' role='img' aria-label='Right'></div></section>",
    "</div><script src='vi-resize.js'></script></body></html>"
  ), file.path(grid, "grid.html"), useBytes = TRUE)

  axe <- tempfile("pe-axe-")
  dir.create(axe)
  npm_status <- system2(npm, c("install", "--silent", "--prefix", axe, "axe-core@4.10.3"))
  expect_identical(npm_status, 0L)
  pages <- list(
    list(name = "standalone", url = pe_test_file_uri(chart_index)),
    list(name = "grid", url = pe_test_file_uri(file.path(grid, "grid.html"))),
    list(name = "board", url = pe_test_file_uri(board_index)),
    list(name = "sections", url = pe_test_file_uri(sections_index)),
    list(name = "tabs", url = pe_test_file_uri(tabs_index))
  )
  spec <- tempfile(fileext = ".json")
  jsonlite::write_json(pages, spec, auto_unbox = TRUE)
  out <- tempfile(fileext = ".json")
  err <- tempfile(fileext = ".log")
  status <- system2(node, c(
    testthat::test_path("resize-separator-runner.mjs"),
    file.path(axe, "node_modules", "axe-core", "axe.js"),
    spec,
    shQuote(chrome)
  ), stdout = out, stderr = err)
  expect_identical(status, 0L, info = paste(readLines(err, warn = FALSE), collapse = "\n"))
  report <- jsonlite::read_json(out, simplifyVector = FALSE)
  allowed <- c("landmark-one-main", "page-has-heading-one", "region", "color-contrast")

  grid_result <- report$grid$result
  expect_equal(unlist(grid_result$capture$boards[[1]]$widths), c(0.8, 1.2))
  grid_focusable <- focusable(grid_result$before)
  expect_true(length(grid_focusable) >= 2)
  expect_true(all(vapply(grid_focusable, function(handle) isTRUE(handle$inRange) && nzchar(handle$text), logical(1))))
  stepped <- pair_px(grid_result$column$stepped)
  original <- pair_px(grid_result$column$text)
  expect_identical(stepped, original + c(16L, -16L))
  expect_equal(grid_result$column$home, grid_result$column$min)
  expect_equal(grid_result$rowKey$step, 16)
  expect_equal(grid_result$rowKey$home, grid_result$rowKey$min)
  expect_equal(grid_result$rowKey$min, 100)

  stand_focusable <- focusable(report$standalone$result$before)
  expect_true(length(stand_focusable) >= 1)
  expect_true(all(vapply(stand_focusable, function(handle) isTRUE(handle$inRange), logical(1))))
  corner <- Filter(function(handle) grepl("vi-resize-se", handle$className, fixed = TRUE), report$standalone$result$before)
  expect_length(corner, 1)
  expect_equal(corner[[1]]$tabIndex, -1)
  expect_identical(corner[[1]]$ariaHidden, "true")
  expect_equal(report$standalone$result$keyboard$step, 16)
  expect_equal(report$standalone$result$keyboard$shift, 32)
  expect_equal(report$standalone$result$keyboard$home, report$standalone$result$keyboard$min)
  expect_equal(report$standalone$result$keyboard$height$step, 16)
  expect_equal(report$standalone$result$keyboard$height$pageStep, 160)
  expect_equal(report$standalone$result$capture$hosts[[1]]$width, 640)
  expect_equal(report$standalone$result$capture$hosts[[1]]$height, 400)

  board_focusable <- focusable(report$board$result$before)
  expect_true(length(board_focusable) >= 2)
  expect_true(all(vapply(board_focusable, function(handle) isTRUE(handle$inRange) && nzchar(handle$text), logical(1))))
  expect_true(any(vapply(board_focusable, function(handle) grepl("vi-resize-col", handle$className, fixed = TRUE), logical(1))))
  expect_identical(report$board$result$capture$boards[[1]]$id != "", TRUE)

  expect_identical(report$tabs$result$tabKey$orientation, "horizontal")
  # The R tab panel is content-box with a 1px border, so the border-box reading
  # grows by the 16px step plus that existing border. The drag math is unchanged.
  expect_equal(report$tabs$result$tabKey$step, 18)
  if (!is.null(report$sections$result$sectionKey)) {
    expect_identical(report$sections$result$sectionKey$orientation, "horizontal")
    expect_true(report$sections$result$sectionKey$step >= 16)
  }

  for (name in names(report)) {
    item <- report[[name]]
    expect_null(item$error, info = name)
    ids <- vapply(item$axe$violations, function(row) row$id, "")
    expect_false(any(ids == "aria-required-attr"), info = name)
    expect_true(all(ids %in% allowed), info = paste(name, paste(ids, collapse = ",")))
    expect_identical(item$axe$version, "4.10.3")
  }
})
