# A normal installed session. No namespace copy and no unexported calls.

test_that("exported discovery and chart lifecycle need no internal functions", {
  exports <- getNamespaceExports("PlotEngine")
  expect_true(all(c(
    "Discover", "Bars", "Lines", "Points", "Heatmap", "Forest", "Surface3D", "Scene",
    "Display", "World", "Update", "Save", "Open", "Export", "State", "TitleParams"
  ) %in% exports))
  expect_false(any(c(
    "vi_bar", "vi_line", "vi_discover", "vi_spec_validate", "vi_spec_inspect",
    "vi_customize", "vi_update", "vi_scene", "vi_prepare_frames"
  ) %in% exports))
  index <- Discover()
  expect_true(is.character(index$families) && length(index$families) >= 1L)
  expect_true("Bars" %in% index$families)
  expect_true(all(c("Update", "Save", "Open", "Export", "Display") %in% index$operations))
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

test_that("active installed instructions name only the exported API", {
  active <- c(
    "AGENT_USABILITY.md",
    "AGENT_EFFECTIVENESS.md",
    "AGENT_RELIABILITY_4.md",
    "PRODUCT_EXPERIENCE_3.md",
    "HUMAN_EXPERIENCE_2.md",
    "HUMAN_AGENT_EXPERIENCE.md",
    "UPDATE_PRESENTATION.md",
    "UPDATE_RECOVERY.md",
    "EVOLUTION.md",
    "CAPABILITY_INTELLIGENCE.md"
  )
  for (file in active) {
    path <- system.file(file, package = "PlotEngine", mustWork = TRUE)
    text <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    expect_false(grepl("\\bvi_[A-Za-z0-9_]+\\(", text), info = file)
  }
  archived <- c(
    "agent-effectiveness-3.0/README.md",
    "agent-effectiveness-3.0/archived-instructions/AGENT_USABILITY.md",
    "agent-effectiveness-3.0/archived-instructions/AGENT_EFFECTIVENESS.md",
    "ar4/README.md"
  )
  for (file in archived) {
    path <- system.file(file, package = "PlotEngine", mustWork = TRUE)
    text <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    expect_match(text, "Not current", fixed = TRUE, info = file)
  }
  examples <- c(
    "decision-frontier.R", "financial-claim.R", "inquiry-scope.R",
    "mathematical-structure.R", "measurement-architecture.R", "network-diffusion.R",
    "probability-geometry.R", "ranking-stability.R", "regime-forecast.R",
    "structural-decomposition.R", "survey-population.R"
  )
  for (file in examples) {
    path <- system.file("examples", file, package = "PlotEngine", mustWork = TRUE)
    text <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    expect_false(grepl("\\bvi_[A-Za-z0-9_]+\\(", text), info = file)
  }
})
