# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("distinct numeric groups keep exact values and leave the source chart alone", {
 d <- data.table::data.table(panel = c(1, 1 + 2^-52, 1, 1 + 2^-52), x = c(0, 0, 2, 2), y = c(1 + 2^-52, -0, 3, 8))
 source <- .pe_family_engines$Lines(d, "x", "y")
 before <- serialize(source, NULL)
 b <- .pe_family_engines$Lines(d, "x", "y", group = "panel", display = "grid")
 expect_s3_class(b, "vi_board")
 expect_length(b$panels, 2)
 expect_identical(vi_plot_option(b$panels[[1]]$chart)$title$text, format(1, digits = 17, trim = TRUE))
 expect_identical(vi_plot_option(b$panels[[2]]$chart)$title$text, format(1 + 2^-52, digits = 17, trim = TRUE))
 expect_false(identical(vi_plot_option(b$panels[[1]]$chart)$title$text, vi_plot_option(b$panels[[2]]$chart)$title$text))
 expect_identical(b$panels[[1]]$chart$prepared$data$y, c(1 + 2^-52, 3))
 expect_identical(serialize(b$panels[[2]]$chart$prepared$data$y[1], NULL), serialize(-0, NULL))
 expect_identical(b$panels[[2]]$chart$prepared$data$y[2], 8)
 expect_identical(serialize(source, NULL), before)
 edited <- vi_edit_view(b, vi_layout_inspect(b)$layout$ids[[1]], title = "Only the first")
 expect_identical(vi_plot_option(edited$panels[[1]]$chart)$title$text, "Only the first")
 expect_identical(vi_plot_option(edited$panels[[2]]$chart)$title$text, vi_plot_option(b$panels[[2]]$chart)$title$text)
 expect_identical(edited$panels[[2]]$chart$prepared$data$y[2], 8)
})

test_that("independent charts do not inherit another group's range", {
 d <- data.frame(panel = c("A", "A", "B", "B"), x = c(0, 2, 10, 20), y = c(1, 2, 20, 30))
 b <- .pe_family_engines$Lines(d, "x", "y", group = "panel", display = "grid")
 expect_identical(b$panels[[1]]$chart$prepared$data$y, c(1, 2))
 expect_identical(b$panels[[2]]$chart$prepared$data$y, c(20, 30))
 expect_identical(b$panels[[1]]$chart$prepared$data$x, c(0, 2))
 expect_false(identical(b$panels[[1]]$chart$prepared$data$y, b$panels[[2]]$chart$prepared$data$y))
})

test_that("grouped dates and signed values stay the supplied values", {
 dates <- data.frame(panel = c("A", "A", "B", "B"), t = as.Date("2026-10-01") + c(0, 2, 3, 10), y = 1:4)
 b <- .pe_family_engines$Lines(dates, "t", "y", group = "panel", display = "grid")
 expect_identical(b$panels[[1]]$chart$prepared$data$t, as.Date("2026-10-01") + c(0, 2))
 expect_identical(b$panels[[2]]$chart$prepared$data$t, as.Date("2026-10-01") + c(3, 10))
 signed <- data.frame(panel = c("A", "A", "B", "B"), x = "same", g = c("n", "s", "n", "s"), y = c(4, 5, -3, -7), stringsAsFactors = FALSE)
 bars <- .pe_family_engines$Bars(signed, "x", "y", group = "panel", display = "grid")
 expect_identical(bars$panels[[1]]$chart$prepared$data$y, c(4, 5))
 expect_identical(bars$panels[[2]]$chart$prepared$data$y, c(-3, -7))
})

test_that("missing, unknown, empty, and unused group levels are refused or omitted", {
 d <- data.frame(Date = 1:4, Revenue = 1:4, Region = c("North", "North", "East", "East"), stringsAsFactors = FALSE)
 expect_error(.pe_family_engines$Lines(d, "Date", "Revenue", group = "Missing", display = "grid"), "unknown group column")
 missing <- d
 missing$Region[1] <- NA
 expect_error(.pe_family_engines$Lines(missing, "Date", "Revenue", group = "Region", display = "grid"), class = "vi_data_error")
 blank <- d
 blank$Region[1] <- ""
 expect_error(.pe_family_engines$Lines(blank, "Date", "Revenue", group = "Region", display = "grid"), "group values must be present")
 empty <- d[0, ]
 expect_error(.pe_family_engines$Lines(empty, "Date", "Revenue", group = "Region", display = "grid"), "no observed levels")
 leveled <- d
 leveled$Region <- factor(leveled$Region, levels = c("North", "East", "South"))
 board <- .pe_family_engines$Lines(leveled, "Date", "Revenue", group = "Region", display = "grid")
 expect_identical(vi_layout_inspect(board)$layout$ids, c("North", "East"))
 expect_error(.pe_family_engines$Pie(data.frame(name = c("A", "B"), n = c(1, 2), desk = c("Front", "Patio")), label = "name", value = "n", group = "desk"), "keeps each group")
 expect_error(.pe_family_engines$Treemap(data.frame(id = "root", parent = NA, value = 1), roots = "root", group = "id"), "unused argument")
})
