test_that("typed public API preserves direct scientific construction and targeted edits", {
    for (n in c("Lines", "LineStyleParams", "AxisParams", "SeriesParams", "BarLayer", "Update")) stopifnot(!"..." %in%
        names(formals(get(n))))
    stopifnot(!any(startsWith(getNamespaceExports("PlotEngine"), "vi_")))
    d <- data.table::data.table(Month = c("Jan", "Feb", "Mar"), Revenue = c(-0, 1, 3), Forecast = c(1,
        2, 4), Volume = c(5, 6, 7))
    c <- Lines(d, x = "Month", y = c("Revenue", "Forecast"), y_axis = c(0L, 1L), TitleParams = TitleParams(text = "Revenue Performance",
        TextStyleParams = TextStyleParams(fontSize = 22)), LineStyleParams = LineStyleParams(width = 3),
        AxisParams = AxisParams(
          axis = c("y", "y"),
          index = c(0L, 1L),
          name = c("Revenue", "Rate"),
        ), SeriesParams = SeriesParams(target = "Forecast", LineStyleParams = LineStyleParams(width = 2,
            type = "dashed")), layers = list(BarLayer(y = "Volume", axis = 1L, id = "volume", ItemStyleParams = ItemStyleParams(opacity = 0.65))))
    o <- PlotOption(c)
    stopifnot(length(o$series) == 3L, length(o$yAxis) == 2L, o$title$textStyle$fontSize == 22)
    stopifnot(identical(vapply(o$series, function(x) as.integer(x$yAxisIndex), 0L), c(0L, 1L, 1L)))
    stopifnot(o$series[[1L]]$lineStyle$width == 3, o$series[[2L]]$lineStyle$width == 2, o$series[[3L]]$id ==
        "volume")
    changed <- Update(c, SeriesParams = SeriesParams(target = "Forecast", LineStyleParams = LineStyleParams(width = 5)))
    stopifnot(identical(PlotOption(changed)$series[[1L]], o$series[[1L]]), PlotOption(changed)$series[[2L]]$lineStyle$width ==
        5)
    f <- tempfile(fileext = ".rds")
    Save(changed, f)
    opened <- Open(f)
    expect_identical(PlotOption(opened), PlotOption(changed))
})

test_that("typed live updates use sparse native options and retain the pending template", {
    d <- data.table::data.table(x = c(1, 2), a = c(-0, 1), b = c(3, 4))
    c <- Lines(d, x = "x", y = c("a", "b"), LineStyleParams = LineStyleParams(width = 3))
    sent <- new.env(parent = emptyenv())
    sent$messages <- list()
    session <- new.env(parent = emptyenv())
    session$input <- list()
    session$sendCustomMessage <- function(type, message) sent$messages[[length(sent$messages) + 1L]] <- list(type = type,
        message = message)
    p <- Live("plot", session, chart = c)
    Update(p, SeriesParams = SeriesParams(target = "b", LineStyleParams = LineStyleParams(width = 5)))
    wire <- jsonlite::fromJSON(sent$messages[[1L]]$message, simplifyVector = FALSE)$x
    expect_identical(wire$op, "patch")
    expect_null(wire$option$dataset)
    expect_true(all(vapply(wire$option$series, function(s) is.null(s$data) && is.null(s$encode), logical(1))))
    expect_equal(PlotOption(p$chart)$series[[2L]]$lineStyle$width, 5)
    expect_identical(PlotOption(p$chart)$series[[1L]], PlotOption(c)$series[[1L]])
    expect_identical(p$pending_chart, p$chart)
    expect_equal(p$sequence, 1L)
})

test_that("typed theme and composition operations preserve existing retained lifecycles", {
    base <- Theme("nocturne")
    custom <- Theme("custom", extends = base, LineStyleParams = LineStyleParams(width = 7), TitleParams = TitleParams(TextStyleParams = TextStyleParams(fontSize = 24)))
    f <- tempfile(fileext = ".json")
    Save(custom, f)
    reopened <- Open(f)
    d <- data.table::data.table(x = c("Jan", "Feb", "Jan", "Feb"), y = c(1, 2, 3, 4), g = c("A", "A",
        "B", "B"))
    c <- Lines(d[g == "A"], x = "x", y = "y", theme = reopened)
    expect_equal(PlotOption(c)$series[[1L]]$lineStyle$width, 7)
    expect_error(LegendParams(orient = "diagonal"), "accepted values")
    grid <- Lines(d, x = "x", y = "y", group = "g", DisplayParams = DisplayParams(type = "grid"), LineStyleParams = LineStyleParams(width = 4))
    expect_s3_class(grid, "vi_board")
    board <- Display(list(groups = grid, single = c))
    changed <- Update(board, view = list("groups", 2L), TitleParams = TitleParams(text = "B only"))
    expect_identical(changed$panels[[2L]], board$panels[[2L]])
    f <- tempfile(fileext = ".rds")
    Save(changed, f)
    expect_s3_class(Open(f), "vi_board")
    supplied <- data.table::data.table(state = c(0L, 0L, 1L, 1L), id = c("a", "b", "a", "b"), x = c(1,
        2, 1, 2), y = c(-0, 2, 1, 3))
    world <- World(supplied, list(Lines(supplied, x = "x", y = "y")), time = "state", keys = "id")
    expect_s3_class(world, "vi_board")
    edited <- Update(world, view = 1L, LineStyleParams = LineStyleParams(width = 6))
    f <- tempfile(fileext = ".rds")
    Save(edited, f)
    expect_s3_class(Open(f), "vi_board")
})

test_that("additional native effect-scatter layers retain their actual type", {
    d <- data.table::data.table(x = c(1, 2), a = c(3, 4), b = c(5, 6))
    c <- Lines(d, x = "x", y = "a", layers = list(EffectScatterLayer(y = "b", axis = 1L, id = "events")))
    expect_s3_class(c, "vi_visualization")
    expect_identical(PlotOption(c)$series[[2L]]$type, "effectScatter")
    expect_equal(PlotOption(c)$series[[2L]]$yAxisIndex, 1L)
    f <- tempfile(fileext = ".rds")
    Save(c, f)
    expect_identical(PlotOption(Open(f))$series[[2L]]$type, "effectScatter")
})

test_that("typed presentation cannot replace supplied observations or existing ids", {
    d <- data.table::data.table(x = c(1, 2), a = c(3, 4))
    c <- Lines(d, x = "x", y = "a")
    before <- PlotOption(c)
    expect_error(Update(c, SeriesParams = SeriesParams(target = "a", data = c(99, 100))), "cannot replace admitted")
    expect_error(Update(c, SeriesParams = SeriesParams(target = "a", id = "replacement")), "UPDATE_IDENTITY")
    expect_identical(PlotOption(c), before)
})

test_that("typed native construction and explicit data updates reuse admitted lifecycles", {
    c <- NativeChart(SeriesParams = SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(type = "line", data = c(1, 2, 3)))),
        XAxisParams = XAxisParams(type = "category", data = c("A", "B", "C")),
        YAxisParams = YAxisParams(type = "value"))
    expect_identical(PlotOption(c)$series[[1L]]$type, "line")
    expect_equal(PlotOption(c)$series[[1L]]$data, c(1, 2, 3))
    f <- tempfile(fileext = ".rds")
    Save(c, f)
    expect_equal(PlotOption(Open(f)), PlotOption(c))
    a <- Lines(data.table::data.table(x = c(1, 2), y = c(3, 4)), x = "x", y = "y")
    b <- Update(a, data = data.table::data.table(x = c(1, 2), y = c(5, 6)), TitleParams = TitleParams(text = "Replacement"))
    expect_equal(b$prepared$data$y, c(5, 6))
    expect_equal(a$prepared$data$y, c(3, 4))
    expect_equal(PlotOption(b)$title$text, "Replacement")
    expect_true("global" %in% names(formals(ColorParams)))
    expect_identical(PlotEngine:::.pe_native(ColorParams(global = TRUE))$global, TRUE)
})

test_that("canonical constructor stack and native 3D axis formals remain usable", {
    d <- data.table::data.table(x = c("A", "B"), a = c(1, 2), b = c(3, 4))
    c <- Areas(d, x = "x", y = c("a", "b"), SeriesParams = SeriesParams(stack = "total"))
    expect_equal(vapply(PlotOption(c)$series, `[[`, "", "stack"), c("total", "total"))
    expect_error(Update(c, SeriesParams = SeriesParams(stack = "other")), "cannot replace admitted")
    g <- data.table::data.table(month = c("Jan", "Feb"), region = c("Harbor", "Market"), amount = c(18, 16))
    grouped <- Areas(g, x = "month", y = "amount", group = "region", SeriesParams = SeriesParams(stack = "total"))
    expect_equal(unname(vapply(PlotOption(grouped)$series, `[[`, "", "stack")), c("total", "total"))
    expect_true(all(vapply(PlotOption(grouped)$series, function(s) is.null(s$stackStrategy), logical(1))))
    signed <- Bars(g, x = "month", y = "amount", group = "region", stacked = TRUE)
    expect_equal(unname(vapply(PlotOption(signed)$series, `[[`, "", "stack")), c("supplied", "supplied"))
    expect_equal(unname(vapply(PlotOption(signed)$series, `[[`, "", "stackStrategy")), c("samesign", "samesign"))
    f <- tempfile(fileext = ".rds")
    Save(c, f)
    expect_equal(PlotOption(Open(f)), PlotOption(c))
    d <- data.table::data.table(x = c(0, 0, 1, 1), y = c(0, 1, 0, 1), z = c(1, 2, 3, 4))
    c <- Surface3D(d, x = "x", y = "y", z = "z", AxisParams = AxisParams(
      axis = "z3D",
      name = "Supplied height",
      nameGap = 24,
    ), Grid3DParams = Grid3DParams(ViewControlParams = ViewControlParams(distance = 210)))
    z <- PlotOption(c)$zAxis3D
    if (is.null(names(z)))
        z <- z[[1L]]
    expect_equal(z$name, "Supplied height")
    expect_equal(z$nameGap, 24)
    f <- tempfile(fileext = ".rds")
    Save(c, f)
    expect_equal(PlotOption(Open(f)), PlotOption(c))
})

test_that("Update uses typed themes and sends no supplied table for live theme appearance", {
    d <- data.table::data.table(x = c("A", "B"), a = c(1, 2), b = c(3, 4))
    a <- Lines(d, x = "x", y = c("a", "b"), LineStyleParams = LineStyleParams(width = 4))
    theme <- Theme("publication", extends = "studio", TitleParams = TitleParams(TextStyleParams = TextStyleParams(fontSize = 23)))
    b <- Update(a, theme = theme, SeriesParams = SeriesParams(target = "b", LineStyleParams = LineStyleParams(width = 6)))
    expect_identical(b$prepared$data, a$prepared$data)
    expect_false(identical(PlotOption(a)$backgroundColor, PlotOption(b)$backgroundColor))
    expect_equal(PlotOption(b)$series[[1L]]$lineStyle$width, 4)
    expect_equal(PlotOption(b)$series[[2L]]$lineStyle$width, 6)
    patch <- PlotEngine:::.pe_theme_presentation(PlotOption(a), PlotOption(b))
    expect_null(patch$dataset)
    expect_true(all(vapply(patch$series, function(s) is.null(s$data) && is.null(s$encode), logical(1))))
    f <- tempfile(fileext = ".rds")
    Save(b, f)
    expect_equal(PlotOption(Open(f)), PlotOption(b))
})

test_that("grouped multiple supplied measures reuse independent existing axes and layers", {
    d <- data.table::data.table(x = rep(c("a", "b"), 2L), y = c(-0, 1, 3, 4), z = c(10, 20, 30, 40),
        g = rep(c("A", "B"), each = 2L))
    for (display in list(NULL, "single")) {
        c <- Lines(d, x = "x", y = c("y", "z"), y_axis = c(0L, 1L), group = "g", DisplayParams = if (is.null(display))
            NULL
        else DisplayParams(type = display))
        o <- PlotOption(c)
        expect_length(o$series, 4L)
        expect_length(o$yAxis, 2L)
        expect_identical(vapply(o$series, function(s) as.integer(if (is.null(s$yAxisIndex)) 0L else s$yAxisIndex),
            0L), c(0L, 0L, 1L, 1L))
        expect_identical(c$prepared$data, d)
        f <- tempfile(fileext = ".rds")
        Save(c, f)
        expect_equal(PlotOption(Open(f)), o)
    }
    reversed <- Lines(d, x = "x", y = c("y", "z"), y_axis = c(1L, 0L), group = "g")
    expect_identical(vapply(PlotOption(reversed)$series, function(s) as.integer(if (is.null(s$yAxisIndex)) 0L else s$yAxisIndex),
        0L), c(1L, 1L, 0L, 0L))
    expect_identical(reversed$prepared$data, d)
})
