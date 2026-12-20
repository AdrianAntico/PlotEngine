test_that("mixed target modes equal successive updates and survive save reopen", {
    d <- data.table::data.table(x = c(1, 2), Revenue = c(-0, 1), Costs = c(3, 4), Profit = c(5, 6))
    targets <- c("Revenue", "Costs", "Profit")
    original <- Lines(d, x = "x", y = targets)
    vector <- Update(original, SeriesParams = SeriesParams(target = targets, LineStyleParams = LineStyleParams(width = c(4,
        2, 3), type = c(Costs = "dashed"), opacity = 0.8)))
    sequential <- original
    for (i in seq_along(targets)) sequential <- Update(sequential, SeriesParams = SeriesParams(target = targets[[i]],
        LineStyleParams = LineStyleParams(width = c(4, 2, 3)[[i]], opacity = 0.8)))
    sequential <- Update(sequential, SeriesParams = SeriesParams(target = "Costs", LineStyleParams = LineStyleParams(type = "dashed")))
    canon <- function(x) {
        if (is.list(x) && !is.null(names(x))) {
            x <- x[order(names(x))]
            x[] <- lapply(x, canon)
        } else if (is.list(x)) x[] <- lapply(x, canon)
        x
    }
    expect_identical(canon(PlotOption(vector)), canon(PlotOption(sequential)))
    expect_identical(vapply(PlotOption(vector)$series, function(x) x$lineStyle$width, 0), c(4, 2, 3))
    file <- tempfile(fileext = ".rds")
    Save(vector, file)
    expect_equal(PlotOption(Open(file)), PlotOption(vector), tolerance = 0)
    expect_identical(writeBin(d$Revenue, raw()), writeBin(c(-0, 1), raw()))
})

test_that("target vectors validate coverage identities and selective omissions", {
    d <- data.table::data.table(x = 1:2, Revenue = 1:2, Costs = 3:4, Profit = 5:6)
    targets <- c("Revenue", "Costs", "Profit")
    c <- Lines(d, x = "x", y = targets)
    before <- PlotOption(c)
    expect_error(Update(c, SeriesParams = SeriesParams(target = targets, LineStyleParams = LineStyleParams(width = c(1,
        2)))), "complete target coverage")
    expect_error(Update(c, SeriesParams = SeriesParams(target = targets, LineStyleParams = LineStyleParams(width = c(Unknown = 2)))),
        "Unknown selective")
    expect_error(SeriesParams(target = c("Costs", "Costs")), "distinct")
    expect_error(Update(c, SeriesParams = SeriesParams(target = c("Revenue", "Missing"))), "absent or ambiguous")
    expect_error(LineStyleParams(width = c(Revenue = 2, 3)), "mixed naming")
    expect_error(LineStyleParams(width = c(Costs = 2, Costs = 3)), "distinct")
    expect_equal(PlotOption(c), before, tolerance = 0)
    selective <- Update(c, SeriesParams = SeriesParams(target = targets, LineStyleParams = LineStyleParams(width = c(Costs = 2),
        type = c(Revenue = "solid", Profit = "dashed"))))
    ss <- PlotOption(selective)$series
    expect_equal(ss[[1]]$lineStyle$width, before$series[[1]]$lineStyle$width)
    expect_equal(ss[[2]]$lineStyle$width, 2)
    expect_equal(ss[[3]]$lineStyle$type, "dashed")
    cleared <- Update(selective, SeriesParams = SeriesParams(target = targets, LineStyleParams = LineStyleParams(width = perTarget(values = list(Costs = NULL)))))
    expect_true("width" %in% names(PlotOption(cleared)$series[[2]]$lineStyle))
    expect_null(PlotOption(cleared)$series[[2]]$lineStyle$width)
    native <- NativeChart(SeriesParams = SeriesParams(type = "pie", id = "rev", name = "Revenue", data = c(1,
        2)))
    expect_error(Update(native, SeriesParams = SeriesParams(target = c("Revenue", "rev"))), "Duplicate resolved")
})

test_that("native arrays and explicit per-target arrays retain separate meanings", {
    d <- data.table::data.table(x = 1:2, Revenue = 1:2, Costs = 3:4, Profit = 5:6)
    targets <- c("Revenue", "Costs", "Profit")
    c <- Points(d, x = "x", y = targets)
    native <- Update(c, SeriesParams = SeriesParams(target = targets, symbolSize = c(8, 12)))
    expect_equal(lapply(PlotOption(native)$series, function(x) x$symbolSize), rep(list(c(8, 12)), 3),
        tolerance = 0)
    vector <- Update(c, SeriesParams = SeriesParams(target = targets, symbolSize = perTarget(values = list(c(8,
        12), c(9, 13), c(10, 14)))))
    expect_equal(lapply(PlotOption(vector)$series, function(x) x$symbolSize), list(c(8, 12), c(9, 13),
        c(10, 14)), tolerance = 0)
    expect_error(Update(c, SeriesParams = SeriesParams(target = "Costs", ItemStyleParams = ItemStyleParams(opacity = c(0.2,
        0.3)))), "multiple series target")
    expect_error(Update(Lines(d, x = "x", y = targets), SeriesParams = SeriesParams(target = targets,
        LineStyleParams = LineStyleParams(curveness = c(0.1, 0.2, 0.3)))), "not applicable")
    expect_true(all(c("target", "LineStyleParams", "symbolSize") %in% names(formals(SeriesParams))))
    expect_true("width" %in% names(formals(LineStyleParams)))
    expect_true("values" %in% names(formals(perTarget)))
})

test_that("recursive styling works across supported grouped multiple series families", {
    d <- data.table::data.table(x = 1:2, Revenue = 1:2, Costs = 3:4, Profit = 5:6)
    targets <- c("Revenue", "Costs", "Profit")
    for (family in list(Lines, Areas, Bars, Points)) {
        c <- family(d, x = "x", y = targets)
        changed <- Update(c, SeriesParams = SeriesParams(target = targets, ItemStyleParams = ItemStyleParams(opacity = c(0.3,
            0.5, 0.8)), LabelParams = LabelParams(show = c(TRUE, FALSE, TRUE)), EmphasisParams = EmphasisParams(ItemStyleParams = ItemStyleParams(opacity = c(Costs = 0.9)))))
        ss <- PlotOption(changed)$series
        expect_equal(vapply(ss, function(s) s$itemStyle$opacity, 0), c(0.3, 0.5, 0.8))
        expect_equal(vapply(ss, function(s) s$label$show, FALSE), c(TRUE, FALSE, TRUE))
        expect_equal(ss[[2]]$emphasis$itemStyle$opacity, 0.9)
    }
})

test_that("named styles follow supplied groups across changed order and archives", {
    d <- data.table::data.table(x = c(1, 2, 1, 2, 1, 2), g = c("a", "a", "b", "b", "c", "c"), y = c(-0,
        1, 3, 4, 5, 6))
    c <- Lines(d, x = "x", y = "y", group = "g")
    targets <- vapply(PlotOption(c)$series, function(s) s$name, "")
    c <- Update(c, SeriesParams = SeriesParams(target = targets, LineStyleParams = LineStyleParams(width = c(4,
        2, 3))))
    c <- Update(c, data = d[.N:1])
    ss <- PlotOption(c)$series
    expect_equal(vapply(ss, function(s) s$name, ""), rev(targets))
    expect_equal(vapply(ss, function(s) s$lineStyle$width, 0), c(3, 2, 4))
    file <- tempfile(fileext = ".rds")
    Save(c, file)
    opened <- Open(file)
    expect_equal(vapply(PlotOption(opened)$series, function(s) s$lineStyle$width, 0), c(3, 2, 4))
    expect_identical(writeBin(opened$prepared$data$y, raw()), writeBin(rev(d$y), raw()))
})

test_that("construction mixed layers stacking and 3D share exact target rules", {
    d <- data.table::data.table(x = c(1, 2), Revenue = c(-0, 1), Costs = c(3, 4), Profit = c(5, 6))
    targets <- c("Revenue", "Costs", "Profit")
    stacked <- Bars(d, x = "x", y = targets, SeriesParams = SeriesParams(stack = "supplied", target = targets,
        ItemStyleParams = ItemStyleParams(opacity = c(0.3, 0.5, 0.8))))
    expect_equal(vapply(PlotOption(stacked)$series, function(s) s$stack, ""), rep("supplied", 3))
    expect_equal(vapply(PlotOption(stacked)$series, function(s) s$itemStyle$opacity, 0), c(0.3, 0.5,
        0.8))
    mixed <- Lines(d, x = "x", y = "Revenue", layers = list(BarLayer(y = "Costs"), AreaLayer(y = "Profit")),
        SeriesParams = SeriesParams(target = targets, ItemStyleParams = ItemStyleParams(opacity = c(0.3,
            0.5, 0.8))))
    expect_equal(vapply(PlotOption(mixed)$series, function(s) s$itemStyle$opacity, 0), c(0.3, 0.5, 0.8))
    expect_error(Update(mixed, SeriesParams = SeriesParams(target = targets, LineStyleParams = LineStyleParams(width = c(4,
        2, 3)))), "not applicable")
    rows <- list(c(-0, 1, 1), c(1, 2, 3))
    gl <- NativeChart(SeriesParams = SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(type = "scatter3D", id = "a", name = "A",
        data = rows), SeriesParams(type = "scatter3D", id = "b", name = "B", data = rows))), Grid3DParams = Grid3DParams(),
        XAxis3DParams = XAxis3DParams(type = "value"), YAxis3DParams = YAxis3DParams(type = "value"),
        ZAxis3DParams = ZAxis3DParams(type = "value"))
    changed <- Update(gl, SeriesParams = SeriesParams(target = c("A", "B"), symbolSize = perTarget(values = c(8,
        12)), ItemStyleParams = ItemStyleParams(opacity = c(0.4, 0.8))))
    expect_equal(vapply(PlotOption(changed)$series, function(s) s$symbolSize, 0), c(8, 12))
    expect_identical(lapply(PlotOption(changed)$series, function(s) s$data), lapply(PlotOption(gl)$series,
        function(s) s$data))
    file <- tempfile(fileext = ".rds")
    Save(changed, file)
    expect_equal(PlotOption(Open(file)), PlotOption(changed), tolerance = 0)
})

test_that("ordinary R capture reuses only the acknowledged retained recipe", {
    d <- data.table::data.table(x = c("A", "B"), y = c(-0, 1))
    c <- Lines(d, x = "x", y = "y", keys = "x")
    session <- new.env()
    session$input <- list()
    session$ns <- identity
    session$sendCustomMessage <- function(...) NULL
    p <- Live("ordinary", session, chart = c)
    ack <- list(chart_id = "engine", revision = 0L, status = "applied", stage = "render_finished", metadata_status = "current",
        selection = list(keys = list("node:19:character:character2:VB")))
    publish <- function(value) {
        session$input$ordinary_vi_state <- as.character(jsonlite::toJSON(value, auto_unbox = TRUE, null = "null",
            digits = NA))
    }
    publish(ack)
    captured <- Snapshot(p)
    expect_s3_class(captured, "plotengine")
    expect_identical(attr(captured, "vi_capture_state")$selection, ack$selection$keys)
    expect_equal(PlotOption(captured)$series, PlotOption(PlotEngine:::vi_render(c))$series, tolerance = 0)
    file <- tempfile(fileext = ".rds")
    Save(captured, file)
    expect_equal(PlotOption(Open(file))$series, PlotOption(PlotEngine:::vi_render(c))$series, tolerance = 0)
    unpainted <- ack
    unpainted$stage <- "model_applied"
    publish(unpainted)
    expect_error(Snapshot(p), "UNSETTLED")
    publish(ack)
    p$sequence <- 1L
    expect_error(Snapshot(p), "RECIPE")
    p$sequence <- 0L
    p$ack_sequence <- -1L
    expect_error(Snapshot(p), "UNSETTLED")
    p$ack_sequence <- 0L
    bad <- ack
    bad$selection$keys <- list(42)
    publish(bad)
    expect_error(Snapshot(p), "SELECTION")
    publish(ack)
    p$retained_capture_sequence <- NULL
    expect_error(Snapshot(p), "RECIPE")
})


test_that("native series columns preserve position, data arrays and singleton marks", {
    lines <- function(width) NativeChart(
        SeriesParams = SeriesParams(
            type = "line", id = paste0("line", 1:3),
            data = perTarget(values = list(c(1, 2), c(3, 4), c(5, 6))),
            LineStyleParams = LineStyleParams(width = width)),
        XAxisParams = XAxisParams(type = "category", data = c("Jan", "Feb")),
        YAxisParams = YAxisParams(type = "value"))
    chart <- lines(c(1, 2, 3))
    series <- PlotOption(chart)$series
    expect_identical(vapply(series, function(s) s$id, ""), paste0("line", 1:3))
    expect_equal(lapply(series, function(s) s$data), list(c(1, 2), c(3, 4), c(5, 6)))
    expect_equal(vapply(series, function(s) s$lineStyle$width, 0), c(1, 2, 3))
    path <- tempfile(fileext = ".rds")
    Save(chart, path)
    expect_identical(PlotOption(Open(path)), PlotOption(chart))
    expect_error(lines(c(1, 2)), "equal lengths")
    mark <- PlotEngine:::.pe_native(MarkLineParams(DataParams = DataParams(yAxis = 400)))
    expect_equal(mark$data, list(list(yAxis = 400)))
    fill <- PlotEngine:::.pe_native(ColorParams(type = "linear",
        ColorStopsParams = ColorStopsParams(offset = c(0, 1), color = c("red", "blue"))))
    expect_equal(fill$colorStops, list(list(offset = 0, color = "red"), list(offset = 1, color = "blue")))
})
