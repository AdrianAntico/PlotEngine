test_that("grouped prepared distributions never join across groups", {
    d <- data.table::data.table(x = c(0, 1, 0, 1), y = c(0.1, 0.3, 0.2, 0.4), g = c("A", "A", "B", "B"))
    prepared <- vi_prepare_distribution(d, "density", metadata = list(roles = list(group = vi_ref("g")),
        method = "supplied upstream"))
    expect_error(vi_distribution(prepared, "density"), class = "vi_chart_error")
    z <- vi_distribution(prepared, "density", group = "g")
    o <- vi_plot_option(z)
    expect_length(o$series, 2L)
    expect_equal(o$series[[1]]$data, list(list(0, 0.1), list(1, 0.3)))
    expect_equal(o$series[[2]]$data, list(list(0, 0.2), list(1, 0.4)))
    expect_identical(z$prepared$metadata$method, "supplied upstream")
    invalid <- z
    invalid$specification$type <- "bar"
    expect_error(vi_plot_option(invalid), "DISTRIBUTION_MAPPING")
    short <- .pe_family_engines$Distribution(d, "x", "y", group = "g")
    expect_length(vi_plot_option(short)$series, 2L)
    expect_s3_class(.pe_family_engines$Distribution(d, "x", "y", group = "g", display = "grid"), "vi_board")
    p <- tempfile(fileext = ".rds")
    vi_save(z, p)
    expect_equal(vi_plot_option(vi_open(p))$series, o$series)
})

test_that("long grouped lines retain independent layers, axes, overrides and identities", {
    d <- data.table::data.table(id = 1:4, g = c("A", "A", "B", "B"), x = c(0, 1, 0, 1), y = c(-0, 1,
        2, 3), limit = c(10, 11, 12, 13))
    z <- Lines(d, x = "x", y = "y", group = "g", layers = list(LineLayer("limit", axis = 1L, name = "Limit",
        LineStyleParams = LineStyleParams(color = "#123456"))), theme = "studio", SeriesParams = SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(target = "A",
        LineStyleParams = LineStyleParams(width = 2)), SeriesParams(target = "B", LineStyleParams = LineStyleParams(width = 2)),
        SeriesParams(target = "A / Limit", LineStyleParams = LineStyleParams(color = "#654321")), SeriesParams(target = "B / Limit",
            LineStyleParams = LineStyleParams(color = "#123456")))))
    o <- vi_plot_option(z)
    expect_identical(vapply(o$series, `[[`, "", "name"), c("A", "B", "A / Limit", "B / Limit"))
    expect_identical(o$series[[3]]$yAxisIndex, 1L)
    expect_length(o$yAxis, 2L)
    expect_equal(o$series[[3]]$data, list(list(0, 10), list(1, 11)))
    expect_identical(o$series[[3]]$lineStyle$color, "#654321")
    plain <- Lines(d, x = "x", y = "y", group = "g", layers = list(LineLayer("limit", axis = 1L, name = "Limit",
        LineStyleParams = LineStyleParams(color = "#123456"))), theme = "studio")
    expect_identical(vi_plot_option(plain)$series[[3]]$lineStyle$color, "#123456")
    edited <- Update(plain, SeriesParams = SeriesParams(target = "A / Limit", LineStyleParams = LineStyleParams(width = 7)))
    expect_identical(vi_plot_option(edited)$series[[3]]$lineStyle$width, 7)
    p <- tempfile(fileext = ".rds")
    vi_save(z, p)
    expect_equal(vi_plot_option(vi_open(p))$series, o$series)
    selected <- vi_plot_option(vi_selection(z, "id"))
    expect_identical(vapply(selected$series, function(q) length(q$data), integer(1)), c(2L, 2L, 2L, 2L))
    expect_equal(vapply(selected$series[[3]]$data, function(p) p[[2]], numeric(1)), d$limit[1:2])
    expect_error(Lines(d, "x", "y", group = "g", layers = list(LineLayer("limit", name = "Limit"), LineLayer("y",
        name = "Limit"))), "SERIES_IDENTITY")
    sparse <- PlotOption(Lines(d, "x", "y", group = "g", layers = list(LineLayer("limit", axis = 2L))))
    expect_length(sparse$yAxis, 3L)
    expect_identical(sparse$series[[3L]]$yAxisIndex, 2L)
    expect_identical(sparse$series[[3L]]$data, list(list(0, 10), list(1, 11)))
})

test_that("default curated single-axis grouped layers preserve authored options", {
    d <- data.table::data.table(id = 1:4, g = c("A", "A", "B", "B"), x = c(0, 1, 0, 1), y = c(1, 2, 3,
        4), limit = c(5, 6, 7, 8))
    z <- Lines(d, "x", "y", group = "g", layers = list(LineLayer("limit", name = "Limit", LineStyleParams = LineStyleParams(color = "#123456"))))
    o <- vi_plot_option(z)
    expect_length(o$series, 4L)
    expect_identical(o$series[[3]]$lineStyle$color, "#123456")
})
