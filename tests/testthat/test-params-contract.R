test_that("Params match typed constructors and template dimensions", {
    d <- data.table::data.table(x = c("A", "B"), y = c(1, -0), caption = c("First", "Second"))
    g <- Bars(data = d, x = "x", y = "y", TitleParams = TitleParams(text = "Revenue", TextStyleParams = TextStyleParams(fontSize = 24)),
        DataZoomParams = DataZoomParams(InsideZoomParams = InsideZoomParams(), SliderZoomParams = SliderZoomParams()), LabelParams = LabelParams(formatter = "{@y}"))
    expect_equal(PlotOption(g)$title$text, "Revenue")
    expect_error(Update(g, LabelParams = LabelParams(formatter = "{@caption}")), "unencoded dimension")
    expect_error(Bars(data = d, x = "x", y = "y", LabelParams = LabelParams(formatter = "{@[3]}")), "unencoded dimension")
    expect_error(TitleParams(TextStyleParams = LineStyleParams(width = 2)), "matching")
    expect_error(TooltipParams(formatter = "{b}", formatterJS = JS("function(p){return p.name;}")), "mutually exclusive")
    expect_false("title" %in% getNamespaceExports("PlotEngine"))
    expect_true(all(c("TitleParams", "SeriesParams", "AxisParams") %in% getNamespaceExports("PlotEngine")))
})

test_that("relationship label roles retain their supplied defaults", {
    nodes <- data.table::data.table(id = c("a", "b"), label = c("First", "Second"))
    links <- data.table::data.table(source = "a", target = "b", value = 2)
    g <- Network(data = nodes, relationships = links)
    expect_equal(PlotOption(g)$series[[1L]]$type, "graph")
    expect_identical(formals(Network)$label, "label")
    expect_identical(formals(Network)$LabelParams, formals(Network)$TitleParams)
})

test_that("normalized omission differs from explicit axis clearing", {
    expect_length(PlotEngine:::.pe_native(YAxisParams()), 0L)
    expect_length(PlotEngine:::.pe_native(AxisParams(axis = "y"))$yAxis, 0L)
    expect_error(AxisParams(axis = NULL), "axis types")
})

test_that("explicit title metrics and legend placement outrank generated media", {
    d <- data.table::data.table(x = 1:4, a = c(-0, 1, 3, 6), b = c(0.2, 0.3, 0.5, 0.7))
    g <- Lines(data = d, x = "x", y = c("a", "b"), y_axis = c(0L, 1L), TitleParams = TitleParams(TextStyleParams = TextStyleParams(fontSize = 24)),
        LegendParams = LegendParams(top = NULL, bottom = 8))
    o <- PlotOption(g)
    expect_equal(o$title$textStyle$fontSize, 24)
    expect_equal(o$legend$bottom, 8)
    for (branch in o$media) {
        if (!is.null(branch$option$title$textStyle$fontSize))
            expect_equal(branch$option$title$textStyle$fontSize, 24)
        if (!is.null(branch$option$legend$bottom))
            expect_equal(branch$option$legend$bottom, 8)
    }
    f <- tempfile(fileext = ".rds")
    Save(g, f)
    expect_equal(PlotOption(Open(f)), o, tolerance = 0)
    custom <- Update(g, MediaParams = MediaParams(QueryParams = QueryParams(maxWidth = 420), OptionParams = OptionParams(TitleParams = TitleParams(TextStyleParams = TextStyleParams(fontSize = 18)),
        LegendParams = LegendParams(bottom = 42))))
    authored <- PlotOption(custom)$media[[1L]]$option
    expect_equal(authored$title$textStyle$fontSize, 18)
    expect_equal(authored$legend$bottom, 42)
})

test_that("retained title edits cannot be undone by a generated fallback", {
    d <- data.table::data.table(x = 1:3, y = c(1, 2, 3))
    original <- Lines(data = d, x = "x", y = "y", TitleParams = TitleParams(text = "Original"))
    changed <- Update(original, TitleParams = TitleParams(text = "Changed"))
    o <- PlotOption(changed)
    expect_equal(o$title$text, "Changed")
    for (branch in o$media) expect_null(branch$option$title[["text"]])
    expect_equal(PlotOption(original)$title$text, "Original")
})

test_that("axis routing excludes ordinary native boolean flags", {
    expect_error(AxisParams(axis = "legacyMinMaxDontInverse"), "axis type")
    d <- data.table::data.table(x = 1:2, y = 3:4)
    g <- Lines(data = d, x = "x", y = "y", legacyMinMaxDontInverseAxis = TRUE)
    expect_true(PlotOption(g)$legacyMinMaxDontInverseAxis)
})

test_that("root and Gauge title contexts keep their native semantics", {
    d <- data.table::data.table(x = 1:2, y = 3:4)
    expect_error(Lines(data = d, x = "x", y = "y", TitleParams = TitleParams(fontSize = 24)), "not applicable")
    expect_equal(PlotEngine:::.pe_native(TitleParams(fontSize = 24)), list(fontSize = 24))
    g <- Gauge(data = data.table::data.table(name = "Supplied", value = 50), label = "name", value = "value",
        min = 0, max = 100)
    item <- PlotOption(g)$series[[1L]]
    target <- if (!is.null(item$id))
        item$id
    else item$name
    changed <- Update(g, SeriesParams = SeriesParams(TitleParams = TitleParams(fontSize = 24)))
    expect_equal(PlotOption(changed)$series[[1L]]$title$fontSize, 24)
})

test_that("omitted series targets apply every existing series without identity guessing", {
    d <- data.table::data.table(x = c("A", "B"), a = c(-0, 1), b = c(3, 4))
    g <- Lines(data = d, x = "x", y = c("a", "b"), SeriesParams = SeriesParams(LineStyleParams = LineStyleParams(width = 3)))
    before <- PlotOption(g)
    expect_true(all(vapply(before$series, function(s) identical(s$lineStyle$width, 3), logical(1))))
    changed <- Update(g, SeriesParams = SeriesParams(LineStyleParams = LineStyleParams(width = 5)))
    expect_true(all(vapply(PlotOption(changed)$series, function(s) identical(s$lineStyle$width, 5), logical(1))))
    expect_identical(changed$prepared$data, g$prepared$data)
    expect_identical(lapply(PlotOption(changed)$series, `[[`, "id"), lapply(before$series, `[[`, "id"))
    expect_error(Update(g, SeriesParams = SeriesParams(LineStyleParams = LineStyleParams(width = perTarget(c(2,
        4))))), "explicit multiple")
})

test_that("native numeric visual dimensions preserve supplied schema and refuse ineffective live edits",
    {
        d <- data.table::data.table(score = c(10, 50, 90), x = c(1, 2, 3), y = c(-0, 1, 4))
        mapping <- VisualMapParams(dimension = 0, min = 0, max = 100, InRangeParams = InRangeParams(symbolSize = c(6,
            24), color = c("#223344", "#FFB454")))
        g <- Points(data = d, x = "x", y = "y", VisualMapParams = mapping)
        expect_identical(PlotEngine:::.vi_chart_payload_columns(g, PlotOption(g)), names(d))
        changed <- Update(g, VisualMapParams = VisualMapParams(dimension = 0, max = 120))
        expect_identical(changed$prepared$data, g$prepared$data)
        f <- tempfile(fileext = ".rds")
        Save(changed, f)
        expect_equal(PlotOption(Open(f)), PlotOption(changed), tolerance = 0)
        expect_error(Points(data = d, x = "x", y = "y", VisualMapParams = VisualMapParams(dimension = 3)),
            "unencoded dimension")
        expect_error(Points(data = d, x = "x", y = "y", VisualMapParams = VisualMapParams(dimension = 0.5)),
            "native integer")
        ordinary <- Points(data = d, x = "x", y = "y")
        session <- new.env()
        session$input <- list()
        session$ns <- identity
        session$sendCustomMessage <- function(...) stop("must refuse before transport")
        proxy <- Live("plot", session, chart = ordinary)
        before <- proxy$sequence
        expect_error(Update(proxy, VisualMapParams = VisualMapParams(dimension = 2)), "unencoded dimension")
        expect_identical(proxy$sequence, before)
    })

test_that("conditional mapping admission does not relax scientific geometry", {
    ordinary <- list(series = list(list(type = "scatter", encode = list(x = "x", y = "y"))))
    changed <- ordinary
    changed$visualMap <- list(dimension = 2, min = 0, max = 100)
    expect_error(PlotEngine:::.vi_config_mapping_check(ordinary, changed), "cannot replace admitted")
    expect_silent(PlotEngine:::.vi_config_mapping_check(ordinary, changed, visual_mapping = TRUE))
    changed$series[[1L]]$encode$y <- "other"
    expect_error(PlotEngine:::.vi_config_mapping_check(ordinary, changed, visual_mapping = TRUE), "cannot replace admitted")
    ordinary$series[[1L]]$type <- "custom"
    changed <- ordinary
    changed$visualMap <- list(dimension = 2)
    expect_error(PlotEngine:::.vi_config_mapping_check(ordinary, changed, visual_mapping = TRUE), "cannot replace admitted")
})

test_that("supplied label columns use native templates without a legacy role alias", {
    d <- data.table::data.table(caption = c("First", "Second"), x = c(1, 2), y = c(-0, 1))
    g <- Points(data = d, x = "x", y = "y", LabelParams = LabelParams(show = TRUE, formatter = "{@caption}"))
    expect_true("caption" %in% PlotEngine:::.vi_chart_payload_columns(g, PlotOption(g)))
    f <- tempfile(fileext = ".rds")
    Save(g, f)
    expect_equal(PlotOption(Open(f)), PlotOption(g), tolerance = 0)
    positioned <- Points(data = d, x = "x", y = "y", LabelParams = LabelParams(formatter = "{@[0]}"))
    expect_identical(PlotEngine:::.vi_chart_payload_columns(positioned, PlotOption(positioned)), names(d))
    expect_error(Points(data = d, x = "x", y = "y", LabelParams = LabelParams(formatter = "{@missing}")))
})

test_that("named target templates preserve native style and exact unmodified peers", {
    d <- data.table::data.table(x = c("A", "B"), a = c(-0, 1), b = c(3, 4), caption = c("First", "Second"))
    g <- Lines(data = d, x = "x", y = c("a", "b"), SeriesParams = SeriesParams(target = c("a", "b"),
        LabelParams = LabelParams(show = TRUE, formatter = perTarget(list(a = "{@caption}")), color = "#FF00AA",
            fontSize = 23)))
    before <- PlotOption(g)
    expect_equal(before$series[[1L]]$label$formatter, "{@caption}")
    expect_true(all(vapply(before$series, function(s) identical(s$label$color, "#FF00AA") && identical(s$label$fontSize,
        23), logical(1))))
    changed <- Update(g, SeriesParams = SeriesParams(target = "a", LabelParams = LabelParams(fontSize = NULL)))
    expect_null(PlotOption(changed)$series[[1L]]$label$fontSize)
    expect_identical(PlotOption(changed)$series[[2L]], before$series[[2L]])
    f <- tempfile(fileext = ".rds")
    Save(changed, f)
    expect_equal(PlotOption(Open(f)), PlotOption(changed), tolerance = 0)
})

test_that("main label projection does not borrow independent annotation data", {
    option <- list(series = list(list(label = list(formatter = "{@main}"), markPoint = list(label = list(formatter = "{@annotation}"),
        data = list(list(value = 1))))))
    refs <- PlotEngine:::.vi_label_transport_refs(option)
    expect_identical(refs$named, "main")
    expect_false(refs$positional)
})
