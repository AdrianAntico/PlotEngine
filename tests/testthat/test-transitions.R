# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("public transitions keep supplied cells and follow the theme", {
  s <- data.table::data.table(id = c(10L, 20L), label = c("Same", "Same"))
  t <- data.table::data.table(from = c(10L, 10L, 20L), to = c(10L, 20L, 20L), value = c(6, 0, 1 + 2^-52))
  raw <- vi_transition_views(s, t, focus = 10L)
  expect_identical(raw$network$option$series[[1]]$edgeLabel$backgroundColor, "rgba(255,255,255,0.94)")
  expect_identical(raw$network$option$series[[1]]$data[[2]]$symbolSize, 26)
  expect_null(raw$network$option$series[[1]]$selectedMode)
  expect_null(raw$network$option$series[[1]]$links[[1]]$name)
  board <- .pe_family_engines$Transitions(s, t, focus = 10L, design = "studio", height = 560, columns = 1)
  mat <- board$panels[[1]]$widget$x$option
  net <- board$panels[[2]]$widget$x$option
  expect_identical(mat$series[[1]]$data[[2]]$value, list(1L, 0L, 0))
  expect_equal(mat$series[[1]]$data[[3]]$value[[3]], 1 + 2^-52)
  expect_identical(mat$grid$left, 95)
  expect_length(net$series[[1]]$links, 1)
  expect_identical(net$series[[1]]$links[[1]]$value, 0)
  expect_identical(net$series[[1]]$links[[1]]$lineStyle$curveness, 0.42)
  expect_identical(net$series[[1]]$data[[1]]$symbolSize, 40)
  expect_identical(net$series[[1]]$data[[2]]$symbolSize, 26)
  expect_identical(net$series[[1]]$edgeLabel$backgroundColor, net$backgroundColor)
  expect_false(identical(tolower(net$series[[1]]$edgeLabel$backgroundColor), "rgba(255,255,255,0.94)"))
  expect_false(identical(net$series[[1]]$data[[1]]$itemStyle[["color"]], net$series[[1]]$data[[2]]$itemStyle[["color"]]))
  expect_identical(net$series[[1]]$selectedMode, "single")
  expect_identical(net$series[[1]]$links[[1]]$name, "Same -> Same")
  expect_match(as.character(net$tooltip$formatter), "dataType", fixed = TRUE)
  expect_match(as.character(mat$tooltip$formatter), "shown===undefined", fixed = TRUE)
  expect_identical(length(mat$series[[1]]$data), 3L)
  aurora <- vi_design_apply(board, "aurora")
  net2 <- aurora$panels[[2]]$widget$x$option
  mat2 <- aurora$panels[[1]]$widget$x$option
  expect_identical(net2$series[[1]]$links[[1]]$value, 0)
  expect_equal(mat2$series[[1]]$data[[3]]$value[[3]], 1 + 2^-52)
  expect_identical(net2$series[[1]]$data[[2]]$symbolSize, 26)
  expect_identical(net2$series[[1]]$data[[1]]$symbolSize, 40)
  expect_identical(net2$series[[1]]$edgeLabel$backgroundColor, net2$backgroundColor)
  expect_false(identical(tolower(net2$backgroundColor), tolower(net$backgroundColor)))
  expect_false(identical(net2$series[[1]]$data[[2]]$itemStyle[["color"]], net$series[[1]]$data[[2]]$itemStyle[["color"]]))
  expect_identical(net2$series[[1]]$links[[1]]$name, "Same -> Same")
})

test_that("long state names keep the supplied zero and widen the matrix", {
  s <- data.table::data.table(id = c("a", "b"), label = c("North Atlantic winter station", "Coastal archive notebook"))
  t <- data.table::data.table(from = "a", to = "b", value = 0)
  board <- .pe_family_engines$Transitions(s, t, design = "studio", height = 560, columns = 1)
  mat <- board$panels[[1]]$widget$x$option
  net <- board$panels[[2]]$widget$x$option
  expect_identical(mat$grid$left, 168)
  expect_identical(mat$yAxis$axisLabel$overflow, "break")
  expect_identical(net$series[[1]]$links[[1]]$value, 0)
  expect_identical(net$series[[1]]$links[[1]]$name, "North Atlantic winter station -> Coastal archive notebook")
})

test_that("scene design keeps an explicit relationship color and retints the default", {
  nodes <- data.frame(id = c("A", "B"), label = c("Input", "Output"), stringsAsFactors = FALSE)
  plain <- .pe_family_engines$Scene(nodes, data.frame(id = "e", source = "A", target = "B", stringsAsFactors = FALSE), design = vi_design(mode = "dark", colors = "#38bdf8"))
  edge <- plain$option$series[[which(vapply(plain$option$series, function(s) identical(s$id, "vi-scene-edges"), logical(1)))]]
  expect_false(identical(tolower(edge$data[[1]]$itemStyle$color), "#5b6d82"))
  expect_identical(plain$option$series[[which(vapply(plain$option$series, function(s) identical(s$id, "vi-scene-nodes"), logical(1)))]]$itemPayload$fill, "#38bdf8")
  held <- .pe_family_engines$Scene(nodes, data.frame(id = "e", source = "A", target = "B", color = "#aa3377", stringsAsFactors = FALSE), design = "studio")
  held_edge <- held$option$series[[which(vapply(held$option$series, function(s) identical(s$id, "vi-scene-edges"), logical(1)))]]
  expect_identical(held_edge$data[[1]]$itemStyle$color, "#aa3377")
  expect_identical(held_edge$data[[1]]$label, NULL)
})
