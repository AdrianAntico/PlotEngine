guide_fixture <- function() {
    data.frame(t = c(0, 2), id = "A", x = c(0.1, 0.2), y = c(1, 2), heading = c("First", "Then"), text = c("Observe the state.",
        "Reverse to compare."), lo = c(-1, -2), hi = c(1, 2))
}

guide_option <- function(w) w$x$option

test_that("supplied explanation and viewport rewind without changing scientific values", {
    d <- guide_fixture()
    w <- vi_evolution(vi_scatter(d, "x", "y"), d, time = "t", keys = "id", guide = .pe_guide_value(GuideParams(heading = "heading",
        text = "text", xlim = c("lo", "hi"))))
    expect_match(w$x$option$title$subtext, "First")
    v <- vi_evolution(w, index = 2L)
    expect_match(v$x$option$title$subtext, "Then")
    expect_equal(v$x$option$xAxis[[1]]$min, -2)
    path <- tempfile(fileext = ".rds")
    vi_save(v, path)
    o <- vi_open(path)
    expect_match(o$x$option$title$subtext, "Then")
    expect_match(vi_evolution(o, index = 1L)$x$option$title$subtext, "First")
    expect_equal(d, guide_fixture())
})

test_that("replacement data replays guide without accumulating previous explanations", {
    d <- guide_fixture()
    w <- vi_evolution(vi_scatter(d, "x", "y"), d, time = "t", keys = "id", guide = .pe_guide_value(GuideParams(text = "text")))
    d$text <- c("Changed first.", "Changed later.")
    v <- vi_evolution(w, frames = d)
    expect_match(v$x$option$title$subtext, "Changed first")
    expect_false(grepl("Observe", v$x$option$title$subtext, fixed = TRUE))
})

test_that("world guide maps prepared state text and invalid roles refuse", {
    d <- guide_fixture()
    w <- vi_world(d, vi_scatter(d, "x", "y"), time = "t", keys = "id", guide = .pe_guide_value(GuideParams(text = "text")))
    expect_match(w$panels[[1]]$widget$x$option$title$subtext, "Observe")
    expect_error(vi_evolution(vi_scatter(d, "x", "y"), d, time = "t", keys = "id", guide = .pe_guide_value(GuideParams(text = "missing"))),
        "VI_GUIDE")
})

test_that("guided shared-presentation caching equals uncached supplied options", {
    d <- guide_fixture()
    f <- vi_prepare_frames(d, "t", "id")
    attr(f, "vi_guide") <- list(text = "text", xlim = c("lo", "hi"))
    chart <- vi_scatter(d, "x", "y")
    build <- PlotEngine:::.vi_evolution_spec
    args <- list(chart, f, 1L, NULL, 1000, FALSE, FALSE, TRUE, NULL, "columns")
    a <- do.call(build, c(args, list(reuse = TRUE)))
    b <- do.call(build, c(args, list(reuse = FALSE)))
    expect_identical(a$frames, b$frames)
    expect_equal(a$compilation, "shared-presentation")
})

test_that("supplied point annotations rewind, save and retain native notes", {
    d <- guide_fixture()
    d$note <- c("Supplied {c} state", "Another exact state")
    chart <- vi_annotation(vi_scatter(d, "x", "y"), 0, 0, "Existing")
    w <- vi_evolution(chart, d, time = "t", keys = "id", guide = .pe_guide_value(GuideParams(point = c("x", "y",
        "note"))))
    points <- function(w) w$x$option$series[[1]]$markPoint$data
    expect_equal(points(w)[[1]]$name, "Existing")
    expect_equal(unlist(points(w)[[2]]$coord), c(0.1, 1))
    expect_equal(points(w)[[2]]$name, "Supplied {c} state")
    expect_equal(points(w)[[2]]$label$formatter, "{b}")
    v <- vi_evolution(w, index = 2)
    expect_equal(unlist(points(v)[[2]]$coord), c(0.2, 2))
    expect_length(points(v), 2)
    p <- tempfile(fileext = ".rds")
    vi_save(v, p)
    o <- vi_open(p)
    expect_equal(points(vi_evolution(o, index = 1)), points(w), tolerance = 0)
    f <- vi_prepare_frames(d, "t", "id")
    attr(f, "vi_guide") <- list(point = c("x", "y", "note"))
    build <- PlotEngine:::.vi_evolution_spec
    args <- list(chart, f, 1L, NULL, 1000, FALSE, FALSE, TRUE, NULL, "columns")
    expect_identical(do.call(build, c(args, list(reuse = TRUE)))$frames, do.call(build, c(args, list(reuse = FALSE)))$frames)
})

test_that("missing point cue leaves scientific observations unchanged", {
    d <- guide_fixture()
    d$ax <- d$ay <- NA_real_
    d$note <- NA_character_
    w <- vi_evolution(vi_scatter(d, "x", "y"), d, time = "t", keys = "id", guide = .pe_guide_value(GuideParams(point = c("ax",
        "ay", "note"))))
    expect_null(w$x$option$series[[1]]$markPoint)
    for (kind in c("partial", "infinite", "text")) {
        z <- d
        z$ax <- z$x
        z$ay <- z$y
        z$note <- "Exact"
        if (kind == "partial")
            z$ax[1] <- NA_real_
        if (kind == "infinite")
            z$ax[1] <- Inf
        if (kind == "text")
            z$note <- 1
        expect_error(vi_evolution(vi_scatter(z, "x", "y"), z, time = "t", keys = "id", guide = .pe_guide_value(GuideParams(point = c("ax",
            "ay", "note")))), "VI_GUIDE")
    }
})

test_that("point cue native styles and scientific signs are retained", {
    d <- data.frame(t = 0, id = "A", x = -0, y = 1 + .Machine$double.eps, note = "Literal {c}")
    chart <- vi_customize(vi_scatter(d, "x", "y"), native = list(series = list(list(markPoint = list(label = list(color = "#001122",
        fontSize = 15), symbolSize = 13)))))
    w <- vi_evolution(chart, d, time = "t", keys = "id", guide = .pe_guide_value(GuideParams(point = c("x", "y",
        "note"))))
    p <- w$x$option$series[[1]]$markPoint$data[[1]]
    expect_equal(p$label$color, "#001122")
    expect_equal(p$label$fontSize, 15)
    expect_equal(p$symbolSize, 13)
    expect_identical(1/p$coord[[1]], -Inf)
    expect_identical(p$coord[[2]], d$y[1])
})

test_that("edge cues use declared viewports without overriding native placement", {
    d <- data.table::data.table(t = 0:2, id = "a", x = c(-1, 1, 0), y = c(0, 0, 1), note = c("left",
        "right", "upper"), lo = -1.2, hi = 1.2)
    c <- vi_evolution(.pe_family_engines$Points(d, "x", "y"), frames = d, time = "t", keys = "id", guide = .pe_guide_value(GuideParams(point = c("x",
        "y", "note"), xlim = c("lo", "hi"), ylim = c("lo", "hi"))))
    positions <- vapply(1:3, function(i) vi_evolution(c, index = i)$x$option$series[[1]]$markPoint$data[[1]]$label$position,
        character(1))
    expect_equal(positions, c("right", "left", "bottom"))
})

test_that("guided captions fit each panel and retain explicit native measures", {
    d <- guide_fixture()
    base <- vi_scatter(d, "x", "y")
    w <- vi_evolution(base, d, time = "t", keys = "id", guide = .pe_guide_value(GuideParams(text = "text")))
    expect_null(w$x$option$title$subtextStyle$width)
    expect_true(all(vapply(w$x$option$media, function(m) is.null(m$option$title$subtextStyle$width),
        logical(1))))
    p <- tempfile(fileext = ".rds")
    vi_save(vi_evolution(w, index = 2L), p)
    o <- vi_open(p)
    expect_identical(attr(o$x, "TOJSON_ARGS"), PlotEngine:::vi_json_args())
    expect_equal(o$x$option, vi_evolution(w, index = 2L)$x$option, tolerance = 0)
    expect_equal(vi_evolution(o, index = 1L)$x$option$title$subtext, w$x$option$title$subtext)
    measured <- vi_evolution(vi_customize(base, native = list(title = list(subtextStyle = list(width = 180)))),
        d, time = "t", keys = "id", guide = .pe_guide_value(GuideParams(text = "text")))
    expect_equal(measured$x$option$title$subtextStyle$width, 180)
    p <- tempfile(fileext = ".rds")
    vi_save(measured, p)
    expect_equal(vi_open(p)$x$option$title$subtextStyle$width, 180)
    expect_equal(d, guide_fixture(), tolerance = 0)
})
