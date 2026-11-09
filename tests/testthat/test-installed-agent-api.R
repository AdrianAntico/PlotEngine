# A normal installed session. No namespace copy and no unexported calls.

test_that("exported discovery and chart lifecycle need no internal functions", {
  exports <- getNamespaceExports("PlotEngine")
  expect_true(all(c(
    "Discover", "Bars", "Lines", "Points", "Heatmap", "Forest", "Surface3D", "Scene",
    "Display", "World", "Update", "Save", "Open", "Export", "State", "Play", "Pause",
    "Seek", "Live", "TitleParams"
  ) %in% exports))
  expect_false(any(c(
    "vi_bar", "vi_line", "vi_discover", "vi_spec_validate", "vi_spec_inspect",
    "vi_customize", "vi_update", "vi_scene", "vi_prepare_frames"
  ) %in% exports))
  index <- Discover()
  expect_true(is.character(index$families) && length(index$families) >= 1L)
  expect_true("Bars" %in% index$families)
  expect_true(all(c("Update", "Save", "Open", "Export", "Display", "Live", "State", "Play", "Pause", "Seek") %in% index$operations))
  card <- Discover("Bars")
  expect_identical(card$name, "Bars")
  expect_true(all(c("data", "x", "y") %in% card$parameters))
  expect_true(grepl("Bars\\(data", card$example))
  observations <- data.frame(x = c("a", "b"), y = c(1, 2))
  chart <- Bars(observations, x = "x", y = "y", TitleParams = TitleParams(text = "Supplied"))
  expect_s3_class(chart, "vi_visualization")
  revised <- data.frame(x = c("a", "b"), y = c(3, 4))
  chart <- Update(chart, data = revised)
  titled <- Update(chart, TitleParams = TitleParams(text = "Revised"))
  expect_match(titled$specification$configuration$native$title$text, "Revised", fixed = TRUE)
  board <- Display(list(titled, Lines(revised, x = "x", y = "y")), columns = 2L)
  expect_s3_class(board, "vi_board")
  archive <- tempfile(fileext = ".rds")
  Save(titled, archive)
  opened <- Open(archive)
  expect_s3_class(opened, "vi_visualization")
  expect_match(opened$specification$configuration$native$title$text, "Revised", fixed = TRUE)
  bundle <- tempfile("pe-agent-export-")
  receipt <- Export(opened, bundle)
  expect_true(is.list(receipt))
  expect_true(file.exists(receipt$index))
  expect_true(file.exists(receipt$manifest))
  unlink(bundle, recursive = TRUE)
  unlink(archive)
})

test_that("playback recovery names Live and not an unexported proxy", {
  chart <- Bars(data.frame(x = c("a", "b"), y = c(1, 2)), x = "x", y = "y")
  for (fn in list(State, Play, Pause, Seek)) {
    message <- tryCatch(fn(chart), error = function(e) conditionMessage(e))
    expect_match(message, "Live(id, session, chart)", fixed = TRUE)
    expect_false(grepl("vi_proxy", message, fixed = TRUE))
  }
})
