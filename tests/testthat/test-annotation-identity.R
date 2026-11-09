test_that("six themed callouts retain exact supplied coordinates and native overrides", {
    d <- data.frame(t = 0, id = "a", x = -0, y = 1 + .Machine$double.eps, note = "Exact {c}")
    for (n in c("studio", "nocturne", "editorial", "aurora", "copper", "ink")) {
        w <- vi_evolution(.pe_family_engines$Points(d, "x", "y", theme = n), d, time = "t", keys = "id",
            guide = .pe_guide_value(GuideParams(point = c("x", "y", "note"))))
        o <- w$x$option
        p <- o$series[[1]]$markPoint$data[[1]]
        expect_equal(p$label$backgroundColor, o$tooltip$backgroundColor)
        expect_equal(p$label$color, o$tooltip$textStyle$color)
        expect_equal(p$itemStyle$color, o$tooltip$borderColor)
        expect_identical(1/p$coord[[1]], -Inf)
        expect_identical(p$coord[[2]], d$y)
        f <- tempfile(fileext = ".rds")
        vi_save(w, f)
        r <- vi_open(f)
        expect_equal(r$x$option$series[[1]]$markPoint, o$series[[1]]$markPoint, tolerance = 0)
    }
})
