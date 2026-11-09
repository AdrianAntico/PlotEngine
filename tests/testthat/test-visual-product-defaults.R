test_that("independent layers may share a supplied measure without style leakage", {
    d <- data.table::data.table(x = c("Jan", "Feb", "Mar"), amount = c(10, 20, 15))
    c <- Bars(d, x = "x", y = "amount", layers = list(LineLayer(y = "amount", name = "amount line", LineStyleParams = LineStyleParams(width = 40))))
    o <- PlotOption(c)
    expect_null(o$series[[1]]$lineStyle)
    expect_equal(o$series[[2]]$lineStyle$width, 40)
    expect_error(Update(c, SeriesParams = SeriesParams(target = "amount", LineStyleParams = LineStyleParams(width = 4))),
        "not applicable")
    f <- tempfile(fileext = ".rds")
    Save(c, f)
    r <- Open(f)
    expect_equal(PlotOption(r)$series[[2]]$lineStyle$width, 40)
})

test_that("matrix category windows keep all supplied cells and explicit dimensions", {
    d <- data.table::CJ(x = paste0("C", seq_len(200)), y = paste0("R", seq_len(150)), sorted = FALSE)
    d[, `:=`(value, seq_len(.N))]
    c <- Heatmap(d, x = "x", y = "y", value = "value")
    o <- PlotOption(c)
    expect_null(c$display$height)
    expect_length(o$series[[1]]$data, 30000L)
    expect_length(o$dataZoom, 4L)
    expect_true(all(vapply(o$dataZoom, function(z) identical(z$filterMode, "none"), logical(1))))
    explicit <- Heatmap(d, x = "x", y = "y", value = "value", height = 520, GridParams = GridParams(top = 90))
    expect_equal(PlotOption(explicit)$grid$top, 90)
    expect_true(PlotOption(explicit)$grid$viLayoutOwned)
})

test_that("density uses native curve geometry and explicit straight lines remain supported", {
    d <- data.table::data.table(x = 0:4, y = c(0, 0.5, NA, 0.3, 0))
    c <- Distribution(d, x = "x", y = "y", kind = "density")
    s <- PlotOption(c)$series[[1]]
    expect_true(s$smooth)
    expect_identical(s$smoothMonotone, "x")
    straight <- Distribution(d, x = "x", y = "y", kind = "density", SeriesParams = SeriesParams(smooth = FALSE))
    expect_false(PlotOption(straight)$series[[1]]$smooth)
})

test_that("nonfinite supplied observations refuse while intentional missing rows remain gaps", {
    for (bad in c(NaN, Inf, -Inf)) expect_error(Lines(data.table::data.table(x = 0:1, y = c(1, bad)),
        x = "x", y = "y"), "NONFINITE")
    c <- Lines(data.table::data.table(x = 0:1, y = c(1, NA_real_)), x = "x", y = "y")
    expect_true(is.na(c$prepared$data$y[[2]]))
})

test_that("generated Heatmap layout does not masquerade as authored geometry", {
    d <- data.table::data.table(x = rep(c("a", "b"), 2), y = rep(c("u", "v"), each = 2), value = 1:4)
    c <- Heatmap(d, x = "x", y = "y", value = "value")
    expect_false(isTRUE(PlotOption(c)$grid$viLayoutOwned))
    own <- Heatmap(d, x = "x", y = "y", value = "value", GridParams = GridParams(top = 91))
    expect_true(PlotOption(own)$grid$viLayoutOwned)
    expect_equal(PlotOption(own)$grid$top, 91)
})

test_that("supplied Scene default dimensions follow coordinate scale", {
    d <- data.table::data.table(id = c("a", "b", "c"), label = c("Alpha", "Beta", "Gamma"), x = c(0,
        1, 2), y = c(0, 0, 1))
    e <- data.table::data.table(source = c("a", "b"), target = c("b", "c"))
    c <- Scene(d, e, layout = "supplied")
    ss <- PlotOption(c)$series
    nodes <- ss[[which(vapply(ss, function(s) identical(s$name, "Nodes"), logical(1)))]]$data
    expect_equal(vapply(nodes, function(n) n$value[[1]], 0), d$x)
    expect_true(all(vapply(nodes, function(n) n$value[[3]] < 1 && n$value[[4]] < 1, logical(1))))
})

test_that("area fill defaults match native opacity and caller values stay highest", {
    d <- data.table::data.table(x = c("a", "b", "c"), y = c(1, 3, 2))
    c <- Areas(d, x = "x", y = "y")
    expect_equal(PlotOption(c)$series[[1]]$areaStyle$opacity, 0.7)
    own <- Areas(d, x = "x", y = "y", AreaStyleParams = AreaStyleParams(opacity = 0.31))
    expect_equal(PlotOption(own)$series[[1]]$areaStyle$opacity, 0.31)
    f <- tempfile(fileext = ".rds")
    Save(own, f)
    expect_equal(PlotOption(Open(f))$series[[1]]$areaStyle$opacity, 0.31)
})

test_that("generated radial/header fitting yields to explicit series geometry", {
    d <- data.table::data.table(stage = c("A", "B"), value = c(10, 5))
    c <- Funnel(d, label = "stage", value = "value")
    expect_true(PlotOption(c)$series[[1]]$viHeaderAuto)
    own <- Update(c, SeriesParams = SeriesParams(top = 155))
    expect_false(PlotOption(own)$series[[1]]$viHeaderAuto)
    expect_equal(PlotOption(own)$series[[1]]$top, 155)
})

test_that("hierarchy labels use theme paper plates and respect native overrides", {
    d <- data.table::data.table(id = c("root", "a", "b"), parent = c(NA_character_, "root", "root"),
        value = c(10, 6, 4))
    c <- Sunburst(d, roots = "root")
    expect_null(c$display$height)
    expect_equal(Sunburst(d, roots = "root", height = 420)$display$height, 420)
    o <- PlotOption(c)
    expect_equal(o$series[[1]]$label$backgroundColor, o$backgroundColor)
    expect_equal(o$series[[1]]$label$textBorderWidth, 0)
    own <- Update(c, LabelParams = LabelParams(color = "#123456", backgroundColor = "#ffffff"))
    expect_equal(PlotOption(own)$series[[1]]$label$color, "#123456")
    expect_equal(PlotOption(own)$series[[1]]$label$backgroundColor, "#ffffff")
})

test_that("density smoothing requires ordered supplied coordinates", {
    for (xs in list(c(0, 2, 1, 3), c(0, 1, 1, 2))) {
        d <- data.table::data.table(x = xs, y = c(0, 0.5, 0.25, 0))
        c <- Distribution(d, x = "x", y = "y", kind = "density")
        expect_false(PlotOption(c)$series[[1]]$smooth)
        expect_identical(c$prepared$data$x, d$x)
    }
    d <- data.table::data.table(x = rep(0:3, 2), y = rep(c(0, 0.5, 0.25, 0), 2), g = rep(c("a", "b"),
        each = 4))
    c <- Distribution(d, x = "x", y = "y", kind = "density", group = "g")
    expect_true(all(vapply(PlotOption(c)$series, function(s) identical(s$smoothMonotone, "x"), logical(1))))
})

test_that("heatmap readings retain contrast and explicit label intent", {
    d <- data.table::data.table(x = c("A", "B"), y = c("row", "row"), v = c(44, 58))
    for (theme in c("nocturne", "editorial")) {
        c <- Heatmap(d, x = "x", y = "y", value = "v", theme = theme)
        o <- PlotOption(c)
        expect_equal(o$series[[1]]$label$backgroundColor, o$backgroundColor)
        expect_equal(o$series[[1]]$label$color, o$textStyle$color)
        own <- Update(c, LabelParams = LabelParams(color = "#123456", backgroundColor = "#ffffff", padding = 0))
        expect_equal(PlotOption(own)$series[[1]]$label$color, "#123456")
        expect_equal(PlotOption(own)$series[[1]]$label$backgroundColor, "#ffffff")
        f <- tempfile(fileext = ".rds")
        Save(own, f)
        expect_equal(PlotOption(Open(f)), PlotOption(own))
    }
})

test_that("authored category navigation survives save and reopen", {
    d <- data.table::data.table(x = c("A", "B", "A", "B"), y = c("r1", "r1", "r2", "r2"), v = c(-0, 1,
        3, 4))
    c <- Heatmap(d, x = "x", y = "y", value = "v")
    q <- Update(c, DataZoomParams = DataZoomParams(
        InsideZoomParams = InsideZoomParams(id = "vi-category-x-inside", startValue = 1, endValue = 1),
        SliderZoomParams = SliderZoomParams(id = "vi-category-x-slider", startValue = 1, endValue = 1),
        ComponentsParams = ComponentsParams(
            InsideZoomParams(id = "vi-category-y-inside", startValue = 1, endValue = 1),
            SliderZoomParams(id = "vi-category-y-slider", startValue = 1, endValue = 1)
        )
    ))
    f <- tempfile(fileext = ".rds")
    Save(q, f)
    expect_equal(PlotOption(Open(f)), PlotOption(q))
    expect_identical(Open(f)$prepared$data$v, d$v)
})

test_that("public facet titles stay authored and group ids stay in partition headers", {
    d <- data.table::data.table(x = c(1, 2, 1, 2), y = c(-0, 1, 3, 4), g = c("A", "A", "B", "B"))
    for (title in c("Supplied", "Why?")) {
        c <- Lines(d, x = "x", y = "y", group = "g", DisplayParams = DisplayParams(type = "grid"),
            TitleParams = TitleParams(text = title))
        expect_identical(vapply(c$panels, function(panel) PlotOption(panel$chart)$title$text, character(1)),
            c(title, title))
        html <- paste(as.character(vi_board_html(c)), collapse = "")
        expect_match(html, "<h3 class=\"vi-partition-header\"[^>]*>A</h3>")
        expect_match(html, "<h3 class=\"vi-partition-header\"[^>]*>B</h3>")
        f <- tempfile(fileext = ".rds")
        Save(c, f)
        r <- Open(f)
        expect_identical(vapply(r$panels, function(panel) PlotOption(panel$chart)$title$text, character(1)),
            c(title, title))
    }
})

test_that("treemap ink does not cover native tile rectangles", {
    d <- data.table::data.table(id = c("root", "a", "b"), parent = c(NA_character_, "root", "root"),
        value = c(10, 6, 4))
    c <- Treemap(d, roots = "root")
    o <- PlotOption(c)
    label <- o$series[[1]]$label
    expect_null(label$backgroundColor)
    expect_equal(label$textBorderWidth, 3)
    expect_equal(label$textBorderColor, o$backgroundColor)
    own <- Update(c, LabelParams = LabelParams(backgroundColor = "#123456", textBorderWidth = 0))
    expect_equal(PlotOption(own)$series[[1]]$label$backgroundColor, "#123456")
    f <- tempfile(fileext = ".rds")
    Save(c, f)
    expect_equal(PlotOption(Open(f)), o)
    expect_identical(Open(f)$prepared$data$value, d$value)
})
