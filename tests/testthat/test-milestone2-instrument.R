# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
# Milestone 2 contracts: supplied holdings, display-only change marks,
# upright sunburst names, a drawn gauge domain, and a centered funnel.
evolution_wire <- function(widget) {
  hook <- which(vapply(widget$jsHooks$render, function(h) {
    identical(h$code, "function(el,x,data){PlotEngine.registerFrames(el,data.wire,x);}")
  }, logical(1)))
  jsonlite::fromJSON(widget$jsHooks$render[[hook]]$data$wire, simplifyVector = FALSE)
}

instrument_states <- function() {
  data.frame(
    t = c(1, 1, 2, 2, 2),
    id = c("A", "B", "A", "B", "C"),
    x = c(0, 1, 0, 1, 2),
    y = c(1, 2, 5, 2, 3),
    hold = c(200, 200, 80, 80, 80),
    scenario = c("base", "base", "base", "base", "base"),
    stringsAsFactors = FALSE
  )
}

test_that("a short scatter ensemble shows the supplied identity", {
  named <- Evolution(instrument_states(), "x", "y", time = "t", keys = "id", type = "scatter")
  series <- named$x$option$series[[1]]
  expect_identical(series$encode$label, "id")
  expect_true(isTRUE(series$label$show))
  quiet <- Evolution(instrument_states(), "x", "y", time = "t", keys = "id", type = "scatter", labels = FALSE)
  expect_false(identical(quiet$x$option$series[[1]]$encode$label, "id"))
})

test_that("holdings stay supplied and change marks compare the previous state", {
  player <- Evolution(instrument_states(), "x", "y", time = "t", keys = "id", scenario = "scenario",
    holding = "hold", emphasize = "change", type = "scatter")
  wire <- evolution_wire(player)
  expect_equal(unlist(wire$x$spec$holdings), c(200, 80))
  expect_identical(wire$x$spec$compilation, "per-frame")
  second <- wire$x$spec$frames[[2]]
  expect_identical(second$metadata$display_change$previous, 1L)
  expect_identical(unlist(second$metadata$display_change$changed), "A")
  expect_true("C" %in% unlist(second$metadata$display_change$appeared))
  expect_false("B" %in% unlist(second$metadata$display_change$changed))
  ring <- NULL
  for (series in second$widget$option$series) if (identical(series$id, "vi:change")) ring <- series
  expect_false(is.null(ring))
  painted <- vapply(ring$data, function(point) paste(point[[1]], point[[2]], sep = ","), "")
  expect_true("0,5" %in% painted)
  expect_false("1,2" %in% painted)
  path <- tempfile(fileext = ".rds")
  on.exit(unlink(path), add = TRUE)
  vi_save(player, path)
  opened <- vi_open(path)
  expect_equal(unlist(evolution_wire(opened)$x$spec$holdings), c(200, 80))
  edited <- vi_evolution(opened, interval = 250)
  edited_wire <- evolution_wire(edited)
  expect_equal(unlist(edited_wire$x$spec$holdings), c(200, 80))
  expect_equal(edited_wire$x$spec$interval, 250)
})

test_that("disagreeing or short holdings are refused and repeated keys are refused only for change", {
  broken <- instrument_states()
  broken$hold[2] <- 180
  expect_error(Evolution(broken, "x", "y", time = "t", keys = "id", holding = "hold"), "VI_HOLDING")
  short <- instrument_states()
  short$hold <- 10
  expect_error(Evolution(short, "x", "y", time = "t", keys = "id", holding = "hold"), "16")
  extra <- instrument_states()[1, ]
  dup <- rbind(instrument_states(), extra)
  expect_error(Evolution(dup, "x", "y", time = "t", keys = "id", emphasize = "change"), "at most one row")
  expect_error(Evolution(dup, "x", "y", time = "t", keys = "id"), "at most one row")
})

test_that("the gauge domain is a color stop and sunburst names stay upright", {
  gauge <- .pe_family_engines$Gauge(data.frame(name = "Temperature", value = -12), "value", -40, 60, "name")
  track <- vi_plot_option(gauge)$series[[1]]$axisLine$lineStyle$color
  expect_equal(track[[1]][[1]], 1)
  expect_match(track[[1]][[2]], "^#")
  nodes <- data.frame(
    id = c("all", "a", "b"),
    parent = c(NA, "all", "all"),
    value = c(10, 6, 4),
    name = c("All", "Alpha", "Beta"),
    stringsAsFactors = FALSE
  )
  sun <- vi_plot_option(.pe_family_engines$Sunburst(nodes, "all", label = "name"))
  expect_equal(sun$series[[1]]$levels[[2]]$label$rotate, 0)
  expect_identical(sun$series[[1]]$data[[1]]$children[[1]]$name, "Alpha")
  stages <- data.frame(stage = c("Inquire", "Qualify"), value = c(120, 74), stringsAsFactors = FALSE)
  funnel <- vi_plot_option(.pe_family_engines$Funnel(stages, "stage", "value"))
  expect_identical(funnel$series[[1]]$left, "18%")
  expect_identical(funnel$series[[1]]$width, "64%")
  expect_identical(funnel$series[[1]]$maxSize, "76%")
  expect_false(grepl("\\{d\\}", jsonlite::toJSON(funnel$tooltip), fixed = FALSE))
})
