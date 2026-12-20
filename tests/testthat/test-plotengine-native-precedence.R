test_that("typed native header and grid intent outrank generated responsive branches", {
    d <- data.table::data.table(x = c("a", "b"), y = c(-0, 1))
    base <- Bars(d, "x", "y")
    before <- PlotOption(base)
    configured <- Bars(d, "x", "y", TitleParams = TitleParams(TextStyleParams = TextStyleParams(width = 144,
        overflow = "truncate")), GridParams = GridParams(left = 91, containLabel = TRUE, outerBoundsMode = "none"))
    changed <- Update(base, TitleParams = TitleParams(TextStyleParams = TextStyleParams(width = 144,
        overflow = "truncate")), GridParams = GridParams(left = 91, containLabel = TRUE, outerBoundsMode = "none"))
    for (c in list(configured, changed)) {
        o <- PlotOption(c)
        root_title <- .vi_config_components(o$title)[[1L]]
        expect_identical(root_title$textStyle$width, 144)
        expect_identical(root_title$textStyle$overflow, "truncate")
        for (m in o$media) {
            part <- .vi_config_components(m$option$title)
            title <- .vi_object_merge(root_title, if (length(part))
                part[[1L]]
            else list())
            root_grid <- .vi_config_components(o$grid)[[1L]]
            part <- .vi_config_components(m$option$grid)
            grid <- .vi_object_merge(root_grid, if (length(part))
                part[[1L]]
            else list())
            expect_identical(title$textStyle$width, 144)
            expect_identical(title$textStyle$overflow, "truncate")
            expect_identical(grid$left, 91)
            expect_true(grid$containLabel)
            expect_identical(grid$outerBoundsMode, "none")
        }
        expect_identical(o$dataset, before$dataset)
        expect_identical(c$prepared$data, base$prepared$data)
        f <- tempfile(fileext = ".rds")
        Save(c, f)
        expect_equal(PlotOption(Open(f)), o)
    }
    expect_identical(PlotOption(base), before)
})

test_that("empty typed native configurations are objects and explicit arrays remain arrays", {
    empty <- .pe_native(TextStyleParams())
    expect_identical(names(empty), character())
    expect_identical(as.character(jsonlite::toJSON(empty, auto_unbox = TRUE)), "{}")
    title <- .pe_native(TitleParams(TextStyleParams = TextStyleParams()))
    expect_identical(as.character(jsonlite::toJSON(title, auto_unbox = TRUE)), "{\"textStyle\":{}}")
    rich <- .pe_native(TitleParams(TextStyleParams = TextStyleParams(RichParams = RichParams(NamedComponentsParams=NamedComponentsParams(names = "note",
        ComponentsParams = ComponentsParams(RichParams()))))))
    expect_identical(as.character(jsonlite::toJSON(rich, auto_unbox = TRUE)), "{\"textStyle\":{\"rich\":{\"note\":{}}}}")
    expect_identical(.pe_native(TitleParams(TextStyleParams = NULL))$textStyle, NULL)
    empty_series <- jsonlite::fromJSON(as.character(jsonlite::toJSON(.pe_native(SeriesParams(type = "line", data = list())),
        auto_unbox = TRUE)), simplifyVector = FALSE)
    expect_identical(empty_series$type, "line")
    expect_length(empty_series$data, 0L)
    expect_error(TitleParams(TextStyleParams = TextStyleParams(left = 1)), "unused argument|compatible|union")
})

test_that("native runtime accepts recovered data unions and preserves rejection boundaries", {
    raw <- list(xAxis = list(type = "category", data = c("a", "b")), yAxis = list(type = "value"), series = list(list(type = "line",
        data = c(-0, 1))))
    vi_config_validate(raw)
    c <- vi_chart(raw)
    expect_identical(c$option$series[[1L]]$data, raw$series[[1L]]$data)
    typed <- NativeChart(SeriesParams = SeriesParams(type = "line", data = c(-0, 1)), AxisParams = AxisParams(axis = c("x", "y"), type = c("category", "value")))
    expect_identical(PlotOption(typed)$series[[1L]]$data, raw$series[[1L]]$data)
    bad <- raw
    bad$series[[1L]]$data <- list(list(value = Inf))
    expect_error(vi_config_validate(bad), "non-finite|schema")
    bad <- raw
    bad$series[[1L]]$data <- list(list(value = new.env()))
    expect_error(vi_config_validate(bad), "R value|schema")
    gradient <- BackgroundColorParams(x = 0, y = 0, x2 = 0, y2 = 1, ColorStopsParams = ColorStopsParams(ComponentsParams=ComponentsParams(ColorStopsParams(offset = 0,
        color = "red"), ColorStopsParams(offset = 1, color = "blue"))))
    expect_identical(.pe_native(gradient)$colorStops[[1L]]$offset, 0)
})

test_that("source-declared opaque custom data still rejects hostile and nonfinite values", {
    o <- list(series = list(list(type = "custom", data = list(list(value = list(1, 2), name = "supplied")),
        select = list(itemStyle = list(borderWidth = 2)))))
    expect_silent(vi_config_validate(o))
    bad <- o
    bad$series[[1]]$data[[1]]$value <- list(1, Inf)
    expect_error(vi_config_validate(bad), "non-finite")
    bad <- o
    bad$series[[1]]$select$itemStyle <- new.env()
    expect_error(vi_config_validate(bad), "environment|R value|option schema")
    bad <- o
    bad$series[[1]]$select$itemStyle <- list(borderWidth = Inf)
    expect_error(vi_config_validate(bad), "non-finite")
    expect_true(.pe_authority()$nodes[["CustomSeriesOption.select"]]$open)
    expect_false(.pe_authority()$nodes[["TitleOption"]]$open)
})
