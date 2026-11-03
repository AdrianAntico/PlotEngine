test_that("network and sankey keep supplied endpoints and paint only the display", {
  nodes <- data.frame(
    id = c("a", "b", "c", "d"),
    label = c("Alpha", "Beta", "Shared", "Quiet"),
    stringsAsFactors = FALSE
  )
  links <- data.frame(
    source = c("a", "b", "a", "c"),
    target = c("c", "c", "b", "d"),
    flow = c(7.25, 2, 0, 4),
    stringsAsFactors = FALSE
  )
  prepared <- vi_prepare_network(nodes, links, metadata = list(source = list(id = "relation-atlas")))
  net <- vi_plot_option(vi_network(prepared, label = "label", weight = "flow", layout = "circular"))
  series <- net$series[[1]]
  expect_identical(vapply(series$data, `[[`, "", "id"), c("a", "b", "c", "d"))
  expect_identical(vapply(series$links, `[[`, numeric(1), "value"), c(7.25, 2, 0, 4))
  expect_null(series$links[[4]]$lineStyle)
  expect_false(isTRUE(all.equal(series$links[[1]]$lineStyle$curveness, series$links[[2]]$lineStyle$curveness)))
  expect_identical(series$edgeSymbol, list("none", "arrow"))
  expect_true(isTRUE(series$circular$rotateLabel))
  expect_identical(series$left, 64)
  expect_identical(series$right, 64)
  expect_identical(series$top, 104)
  expect_identical(series$bottom, 104)
  long_nodes <- data.frame(id = c("a", "b"), label = c("North Atlantic winter field station", "Shelter"), stringsAsFactors = FALSE)
  long_links <- data.frame(source = "a", target = "b", stringsAsFactors = FALSE)
  long <- vi_plot_option(vi_network(vi_prepare_network(long_nodes, long_links), label = "label", layout = "circular"))
  expect_null(long$series[[1]]$circular)
  placed_nodes <- data.frame(
    id = c("a", "b"),
    label = c("North Atlantic winter field station", "Coastal pilot notebook 2019 season"),
    x = c(10, 90), y = c(20, 80),
    stringsAsFactors = FALSE
  )
  placed_links <- data.frame(source = "a", target = "b", flow = 6, stringsAsFactors = FALSE)
  placed <- vi_plot_option(vi_network(
    vi_prepare_network(placed_nodes, placed_links),
    label = "label", x = "x", y = "y", weight = "flow", layout = "none"
  ))
  expect_identical(placed$series[[1]]$data[[1]]$x, 10)
  expect_identical(placed$series[[1]]$data[[2]]$x, 90)
  expect_null(placed$series[[1]]$data[[1]]$label)
  expect_identical(placed$series[[1]]$data[[2]]$label$position, "left")
  expect_identical(placed$series[[1]]$label$width, 168)
  expect_identical(placed$series[[1]]$links[[1]]$value, 6)
  held <- vi_plot_option(vi_network(
    vi_prepare_network(placed_nodes, placed_links),
    label = "label", x = "x", y = "y", layout = "none",
    series_options = list(label = list(position = "bottom"))
  ))
  expect_null(held$series[[1]]$data[[2]]$label)
  expect_identical(held$series[[1]]$label$position, "bottom")
  reopened <- vi_customize(vi_network(prepared, label = "label", weight = "flow", layout = "circular"), theme = "aurora")
  reopened_option <- vi_plot_option(reopened)
  expect_identical(reopened_option$series[[1]]$label$textBorderColor, reopened_option$backgroundColor)
  expect_false(identical(tolower(reopened_option$series[[1]]$label$textBorderColor), "#ffffff"))
  expect_identical(vapply(reopened_option$series[[1]]$links, `[[`, numeric(1), "value"), c(7.25, 2, 0, 4))
  expect_false(identical(series$data[[1]]$itemStyle[["color"]], series$data[[2]]$itemStyle[["color"]]))
  expect_identical(series$emphasis$focus, "adjacency")
  expect_true(grepl("VIGraphRelations.tooltip", as.character(net$tooltip$formatter), fixed = TRUE))
  expect_identical(series$edgeLabel$formatter, "{c}")
  expect_false(isTRUE(net$aria$decal$show))
  expect_false(grepl("centrality|community|probability", net$title$subtext, ignore.case = TRUE))
  sankey <- vi_plot_option(vi_sankey(prepared, weight = "flow", label = "label"))
  flow <- sankey$series[[1]]
  expect_identical(vapply(flow$data, `[[`, "", "id"), c("a", "b", "c", "d"))
  expect_identical(vapply(flow$links, function(z) z$value, numeric(1)), c(7.25, 2, 0, 4))
  expect_identical(flow$nodeAlign, "left")
  expect_identical(flow$lineStyle$color, "source")
  expect_false(is.null(flow$data[[1]]$itemStyle[["color"]]))
  expect_false(identical(flow$data[[1]]$itemStyle[["color"]], flow$data[[2]]$itemStyle[["color"]]))
  expect_error(
    vi_sankey(vi_prepare_network(nodes, transform(links, flow = c(1, 1, 1, NA)))),
    class = "vi_chart_error"
  )
})

test_that("an explicit network size and a native sankey color stay put", {
  nodes <- data.frame(id = c("a", "b"), label = c("Alpha", "Beta"), stringsAsFactors = FALSE)
  links <- data.frame(source = "a", target = "b", flow = 3, stringsAsFactors = FALSE)
  prepared <- vi_prepare_network(nodes, links)
  sized <- vi_plot_option(vi_network(prepared, label = "label", node_size = 18, layout = "circular"))
  expect_identical(sized$series[[1]]$data[[1]]$symbolSize, 18)
  held <- vi_plot_option(vi_sankey(
    prepared, weight = "flow",
    series_options = list(itemStyle = list(color = "#112233"), nodeAlign = "right")
  ))
  expect_identical(held$series[[1]]$itemStyle$color, "#112233")
  expect_identical(held$series[[1]]$nodeAlign, "right")
  expect_null(held$series[[1]]$data[[1]]$itemStyle[["color"]])
  expect_identical(held$series[[1]]$links[[1]]$value, 3)
})

test_that("a dense network stays one color and keeps the supplied ring", {
  ids <- sprintf("n%02d", 1:25)
  nodes <- data.frame(id = ids, label = ids, stringsAsFactors = FALSE)
  links <- data.frame(source = ids[-25], target = ids[-1], stringsAsFactors = FALSE)
  big <- vi_plot_option(vi_network(vi_prepare_network(nodes, links), layout = "circular"))
  cols <- vapply(big$series[[1]]$data, function(z) z$itemStyle[["color"]], "")
  expect_length(unique(cols), 1)
  expect_identical(vapply(big$series[[1]]$data, `[[`, "", "id"), ids)
  expect_identical(length(big$series[[1]]$links), 24L)
  expect_null(big$series[[1]]$edgeLabel)
})
