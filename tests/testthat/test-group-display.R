region_ledger <- function() {
    data.frame(Date = rep(1:4, 3), Revenue = c(1, 2, 3, 4, 10, 20, 30, 40, 5, 6, 7, 8), Region = rep(c("North",
        "East", "West"), each = 4), stringsAsFactors = FALSE)
}

panel_revenue <- function(board, i) board$panels[[i]]$chart$prepared$data$Revenue

panel_title <- function(board, i) vi_plot_option(board$panels[[i]]$chart)$title$text

series_names <- function(chart) {
    vapply(vi_plot_option(chart)$series, function(s) if (is.null(s$name))
        ""
    else as.character(s$name), "")
}

test_that("group without a display stays one chart and does not change the table", {
    d <- region_ledger()
    held <- d
    plain <- .pe_family_engines$Lines(data.frame(Date = 1:4, Revenue = c(1, 2, 3, 4)), "Date", "Revenue")
    expect_s3_class(plain, "vi_visualization")
    expect_false(inherits(plain, "vi_board"))
    expect_identical(vapply(vi_plot_option(plain)$dataZoom, function(z) z$type, ""), c("inside", "slider"))
    one <- .pe_family_engines$Lines(d, "Date", "Revenue", group = "Region")
    named <- .pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", display = "single")
    expect_s3_class(one, "vi_visualization")
    expect_identical(series_names(one), c("North", "East", "West"))
    expect_identical(series_names(named), series_names(one))
    expect_identical(one$prepared$data$Revenue, d$Revenue)
    expect_identical(one$prepared$data$Date, d$Date)
    expect_identical(d, held)
})

test_that("grid, tabs, and sections are independent charts in supplied order", {
    d <- region_ledger()
    grid <- .pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", display = "grid")
    alias <- .pe_family_engines$Lines(data = d, x = "Date", y = "Revenue", group = "Region", display = "board")
    expect_s3_class(grid, "vi_board")
    expect_s3_class(alias, "vi_board")
    expect_null(grid$link)
    expect_null(vi_layout_inspect(grid)$columns)
    expect_identical(vi_layout_inspect(grid)$layout$ids, c("North", "East", "West"))
    expect_identical(panel_revenue(grid, 1), c(1, 2, 3, 4))
    expect_identical(panel_revenue(grid, 2), c(10, 20, 30, 40))
    expect_identical(panel_revenue(grid, 3), c(5, 6, 7, 8))
    expect_identical(grid$partition_labels, c("North", "East", "West"))
    expect_identical(grid$panels[[2]]$chart$prepared$data$Date, 1:4)
    expect_false(identical(grid$panels[[1]]$widget$elementId, grid$panels[[2]]$widget$elementId))
    zooms <- lapply(grid$panels, function(p) vi_plot_option(p$chart)$dataZoom)
    expect_true(all(vapply(zooms, function(z) {
        length(z) >= 1 && all(vapply(z, function(item) identical(item$filterMode, "none"), logical(1)))
    }, logical(1))))
    tabs <- .pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", display = "tabs")
    expect_s3_class(tabs, "vi_tabs")
    expect_identical(tabs$titles, c("North", "East", "West"))
    expect_identical(tabs$widgets[[2]]$x$option$dataset$source$Revenue, c(10, 20, 30, 40))
    tab_html <- paste(as.character(vi_tabs_html(tabs)), collapse = "\n")
    tab_ids <- regmatches(tab_html, gregexpr("id=\"htmlwidget-[^\"]+\"", tab_html))[[1]]
    expect_length(unique(tab_ids), 3L)
    sections <- .pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", display = "sections")
    expect_s3_class(sections, "vi_sections")
    expect_identical(sections$titles, c("North", "East", "West"))
    expect_identical(sections$boards[[3]]$panels[[1]]$chart$prepared$data$Revenue, c(5, 6, 7, 8))
    expect_null(sections$link)
})

test_that("advanced layout, one-panel edits, native options, and nesting stay on the existing board",
    {
        d <- region_ledger()
        advanced <- .pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", title = "Revenue",
            native = vi_options(toolbox.show = FALSE), display = list(type = "grid", layout = c("North North",
                "East West"), breakpoints = ComponentsParams(DisplayBreakpointParams(700L, c("North",
                "East", "West"))), widths = c(2, 1), aspects = ComponentsParams(DisplayAspectParams("East",
                1.5))))
        expect_identical(vi_layout_inspect(advanced)$layout$ids, c("North", "East", "West"))
        expect_identical(advanced$layout_options$breakpoints[["700"]], c("North", "East", "West"))
        expect_identical(panel_title(advanced, 1), "Revenue")
        expect_false(vi_plot_option(advanced$panels[[1]]$chart)$toolbox$show)
        expect_false(vi_plot_option(advanced$panels[[3]]$chart)$toolbox$show)
        expect_identical(panel_revenue(advanced, 2), c(10, 20, 30, 40))
        html <- paste(as.character(vi_board_html(advanced)), collapse = "\n")
        expect_match(html, "max-width:700px", fixed = TRUE)
        expect_match(html, "max-width:560px", fixed = TRUE)
        expect_match(html, "span 2", fixed = TRUE)
        north <- advanced$panels[[1]]$chart
        west <- advanced$panels[[3]]$chart
        edited <- vi_edit_view(advanced, "East", title = "East desk")
        expect_identical(panel_title(edited, 2), "East desk")
        expect_identical(edited$panels[[1]]$chart, north)
        expect_identical(edited$panels[[3]]$chart, west)
        expect_identical(panel_revenue(edited, 1), c(1, 2, 3, 4))
        expect_identical(vi_layout_inspect(edited)$layout$ids, c("North", "East", "West"))
        counted <- .pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", display = list(type = "grid",
            columns = 3))
        expect_equal(vi_layout_inspect(counted)$columns, 3)
        side <- .pe_family_engines$Lines(data.frame(Date = 1:3, Revenue = c(8, 8, 8)), "Date", "Revenue",
            title = "Side")
        nested <- .pe_display_engine(regions = edited, side = side)
        expect_identical(vi_layout_inspect(nested)$layout$ids, c("regions", "side"))
        expect_s3_class(nested$panels[[1]]$chart, "vi_board")
        expect_identical(nested$panels[[1]]$chart$panels[[2]]$chart$prepared$data$Revenue, c(10, 20,
            30, 40))
    })

test_that("save and reopen keeps identities and exact group values", {
    d <- region_ledger()
    grid <- .pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", display = "grid")
    path <- tempfile(fileext = ".rds")
    on.exit(unlink(path), add = TRUE)
    vi_save(grid, path)
    opened <- vi_open(path)
    expect_identical(vi_layout_inspect(opened)$layout$ids, c("North", "East", "West"))
    expect_identical(panel_revenue(opened, 1), c(1, 2, 3, 4))
    expect_identical(panel_revenue(opened, 2), c(10, 20, 30, 40))
    expect_identical(opened$panels[[2]]$chart$prepared$data$Date, 1:4)
    expect_identical(opened$panels[[2]]$chart$prepared$data$Region, rep("East", 4))
    tabs <- .pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", display = "tabs")
    tab_path <- tempfile(fileext = ".rds")
    vi_save(tabs, tab_path)
    on.exit(unlink(tab_path), add = TRUE)
    reopened <- vi_open(tab_path)
    expect_identical(reopened$titles, c("North", "East", "West"))
    expect_identical(reopened$widgets[[3]]$x$option$dataset$source$Revenue, c(5, 6, 7, 8))
})

test_that("group order follows the single-chart series order, including factors and interleaving", {
    d <- region_ledger()
    fac <- d
    fac$Region <- factor(fac$Region, levels = c("West", "North", "East"))
    single <- .pe_family_engines$Lines(fac, "Date", "Revenue", group = "Region", display = "single")
    grid <- .pe_family_engines$Lines(fac, "Date", "Revenue", group = "Region", display = "grid")
    expect_identical(series_names(single), grid$partition_labels)
    expect_identical(series_names(single)[[1]], "West")
    expect_identical(panel_revenue(grid, 1), c(5, 6, 7, 8))
    mixed <- data.frame(Date = c(1L, 1L, 2L, 2L), Revenue = c(1, 10, 2, 20), Region = c("North", "East",
        "North", "East"), stringsAsFactors = FALSE)
    parts <- .pe_family_engines$Lines(mixed, "Date", "Revenue", group = "Region", display = "grid")
    expect_identical(vi_layout_inspect(parts)$layout$ids, c("North", "East"))
    expect_identical(parts$panels[[1]]$chart$prepared$data$Revenue, c(1, 2))
    expect_identical(parts$panels[[1]]$chart$prepared$data$Date, c(1L, 2L))
    expect_identical(parts$panels[[2]]$chart$prepared$data$Revenue, c(10, 20))
    spaced <- data.frame(Date = c(1, 1), Revenue = c(4, 9), Region = c("North East", "West"), stringsAsFactors = FALSE)
    named <- .pe_family_engines$Lines(spaced, "Date", "Revenue", group = "Region", display = "grid")
    expect_identical(vi_layout_inspect(named)$layout$ids, c("North_East", "West"))
    expect_identical(named$partition_labels[[1]], "North East")
})

test_that("the other Cartesian families and the legacy facet partition use the same display choice",
    {
        d <- region_ledger()
        bars <- .pe_family_engines$Bars(d, "Date", "Revenue", group = "Region", display = "grid")
        expect_identical(vi_plot_option(bars$panels[[1]]$chart)$series[[1]]$type, "bar")
        expect_identical(panel_revenue(bars, 2), c(10, 20, 30, 40))
        areas <- .pe_family_engines$Areas(d, "Date", "Revenue", group = "Region", display = "sections")
        expect_false(is.null(vi_plot_option(areas$boards[[1]]$panels[[1]]$chart)$series[[1]]$areaStyle))
        expect_identical(areas$boards[[2]]$panels[[1]]$chart$prepared$data$Revenue, c(10, 20, 30, 40))
        points <- .pe_family_engines$Points(d, "Date", "Revenue", group = "Region", display = "tabs")
        expect_identical(points$widgets[[1]]$x$option$series[[1]]$type, "scatter")
        expect_identical(points$widgets[[3]]$x$option$dataset$source$Revenue, c(5, 6, 7, 8))
        plain <- data.frame(Date = 1:6, Revenue = c(1, 2, 3, 10, 20, 30), Region = rep(c("North", "East"),
            each = 3), stringsAsFactors = FALSE)
        grid <- .pe_family_engines$Lines(plain, "Date", "Revenue", group = "Region", display = "grid")
        expect_s3_class(grid, "vi_board")
        expect_identical(vi_layout_inspect(grid)$layout$ids, c("North", "East"))
        values <- lapply(grid$panels, function(p) p$chart$prepared$data$Revenue)
        expect_true(any(vapply(values, function(v) identical(v, c(10, 20, 30)), logical(1))))
        expect_equal(sum(lengths(values)), 6)
        expect_false("Facet" %in% getNamespaceExports("PlotEngine"))
        expect_false("vi_facet" %in% getNamespaceExports("PlotEngine"))
        expect_match(vi_discover()$layout, "DisplayParams=DisplayParams", fixed = TRUE)
    })

test_that("a partitioning display names one group and one known layout", {
    d <- region_ledger()
    expect_error(.pe_family_engines$Lines(d, "Date", "Revenue", display = "grid"), "name one group column")
    expect_error(.pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", display = "mosaic"),
        "display requires")
    expect_error(.pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", display = list(type = "tabs",
        layout = "North")), "spatial layout")
    expect_error(.pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", display = list(type = "grid",
        mosaic = TRUE)), "unknown layout field")
    expect_error(.pe_family_engines$Lines(data.frame(Date = 1, Revenue = 1, Region = ""), "Date", "Revenue",
        group = "Region", display = "grid"), "group values must be present")
    expect_s3_class(.pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", display = list(type = "single")),
        "vi_visualization")
    single <- .pe_family_engines$Lines(d, "Date", "Revenue", group = "Region")
    again <- .pe_family_engines$Lines(d, "Date", "Revenue", group = "Region", display = "grid")
    expect_s3_class(single, "vi_visualization")
    expect_s3_class(again, "vi_board")
})

test_that("families that can stand alone per group use the same display choice", {
    pie <- data.frame(name = c("A", "B", "A", "B"), n = c(1, 2, 3, 4), desk = c("Front", "Front", "Patio",
        "Patio"), stringsAsFactors = FALSE)
    pies <- .pe_family_engines$Pie(pie, label = "name", value = "n", group = "desk", display = "grid")
    slice_values <- function(chart) unname(vapply(chart$option$series[[1]]$data, function(p) p$value,
        0))
    expect_identical(slice_values(pies$panels[[1]]$chart), c(1, 2))
    expect_identical(slice_values(pies$panels[[2]]$chart), c(3, 4))
    hist <- data.frame(lower = c(0, 1, 0, 1), upper = c(1, 2, 1, 2), count = c(4, 9, 2, 3), site = c("North",
        "North", "East", "East"), stringsAsFactors = FALSE)
    bins <- .pe_family_engines$Histogram(hist, lower = "lower", upper = "upper", count = "count", group = "site",
        display = "tabs")
    expect_s3_class(bins, "vi_tabs")
    expect_identical(bins$titles, c("North", "East"))
    boxes <- data.frame(label = c("A", "B", "A", "B"), lower = c(1, 2, 3, 4), q1 = c(2, 3, 4, 5), median = c(3,
        4, 5, 6), q3 = c(4, 5, 6, 7), upper = c(5, 6, 7, 8), lab = c("One", "One", "Two", "Two"), stringsAsFactors = FALSE)
    drawn <- .pe_family_engines$Boxes(boxes, label = "label", lower = "lower", q1 = "q1", median = "median",
        q3 = "q3", upper = "upper", group = "lab", display = "grid")
    box_median <- function(box) unlist(box, use.names = FALSE)[[3]]
    medians <- vapply(drawn$panels[[2]]$chart$option$series[[1]]$data, box_median, 0)
    expect_identical(unname(medians), c(5, 6))
    heat <- data.frame(x = c("A", "B", "A", "B"), y = c("P", "P", "Q", "Q"), value = c(1, 2, 3, 4), block = c("North",
        "North", "East", "East"), stringsAsFactors = FALSE)
    cells <- .pe_family_engines$Heatmap(heat, x = "x", y = "y", value = "value", group = "block", display = "grid")
    expect_identical(cells$panels[[2]]$chart$prepared$data$value, c(3, 4))
    candles <- data.frame(day = c("Mon", "Tue", "Mon", "Tue"), open = c(1, 2, 5, 6), close = c(2, 1,
        6, 5), low = c(0, 1, 4, 5), high = c(3, 3, 7, 7), book = c("House", "House", "Guest", "Guest"),
        stringsAsFactors = FALSE)
    books <- .pe_family_engines$Candles(candles, x = "day", group = "book", display = "sections")
    expect_s3_class(books, "vi_sections")
    expect_identical(books$boards[[2]]$panels[[1]]$chart$prepared$data$open, c(5, 6))
    forest <- data.frame(label = c("A", "B", "A", "B"), estimate = c(1.5, -0.25, 2, 0.5), lower = c(1,
        -1, 1.5, 0), upper = c(2, 0.5, 2.5, 1), set = c("One", "One", "Two", "Two"), stringsAsFactors = FALSE)
    intervals <- .pe_family_engines$Forest(forest, label = "label", estimate = "estimate", lower = "lower",
        upper = "upper", group = "set", display = "grid")
    forest_field <- function(chart, field) unname(vapply(chart$option$series[[2]]$data, function(item) item[[field]],
        0))
    expect_identical(forest_field(intervals$panels[[1]]$chart, "viEstimate"), c(1.5, -0.25))
    expect_identical(forest_field(intervals$panels[[2]]$chart, "viLower"), c(1.5, 0))
    funnel <- data.frame(stage = c("Visit", "Buy", "Visit", "Buy"), n = c(8, 3, 5, 1), desk = c("Front",
        "Front", "Patio", "Patio"), stringsAsFactors = FALSE)
    stages <- .pe_family_engines$Funnel(funnel, label = "stage", value = "n", group = "desk", display = "grid")
    expect_identical(stages$panels[[2]]$chart$prepared$data$n, c(5, 1))
    parallel <- data.frame(id = c("a", "b", "c", "d"), alpha = c(1, 2, 3, 4), beta = c(4, 3, 2, 1), cohort = c("Week",
        "Week", "End", "End"), stringsAsFactors = FALSE)
    one <- .pe_family_engines$Parallel(parallel, variables = c("alpha", "beta"), id = "id", group = "cohort")
    expect_s3_class(one, "vi_chart")
    panels <- .pe_family_engines$Parallel(parallel, variables = c("alpha", "beta"), id = "id", group = "cohort",
        display = "grid")
    expect_identical(panels$panels[[2]]$chart$option$dataset[[1]]$source$alpha, c(3, 4))
    edited <- vi_edit_view(pies, "Front", title = "Front only")
    expect_identical(edited$panels[[1]]$chart$option$title$text, "Front only")
    expect_identical(slice_values(edited$panels[[2]]$chart), c(3, 4))
})
