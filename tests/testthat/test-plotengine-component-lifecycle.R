test_that("clear replace and reintroduce native components preserve scientific tables", {
    d <- data.table::data.table(x = c("A", "B"), a = c(1, -0), b = c(3, 4))
    c <- Lines(d, x = "x", y = c("a", "b"), LegendParams = LegendParams(ComponentsParams=ComponentsParams(LegendParams(id = "first",
        data = "a"), LegendParams(id = "second", data = "b", orient = "vertical"))))
    before <- PlotOption(c)
    cleared <- Update(c, LegendParams = NULL)
    expect_equal(PlotOption(cleared)$legend, list())
    expect_identical(cleared$prepared$data, c$prepared$data)
    expect_equal(PlotOption(cleared)$series, before$series)
    replaced <- Update(c, LegendParams = LegendParams(ComponentsParams=ComponentsParams(LegendParams(id = "second", right = 12))), replaceMerge = "legend")
    expect_equal(length(PlotOption(replaced)$legend), 1L)
    expect_equal(PlotOption(replaced)$legend[[1L]]$id, "second")
    expect_equal(PlotOption(replaced)$legend[[1L]]$orient, "vertical")
    restored <- Update(cleared, LegendParams = LegendParams(id = "new", show = TRUE))
    expect_equal(.vi_config_components(PlotOption(restored)$legend)[[1L]]$id, "new")
    for (chart in list(cleared, replaced, restored)) {
        f <- tempfile(fileext = ".rds")
        Save(chart, f)
        expect_equal(PlotOption(Open(f)), PlotOption(chart))
    }
    expect_error(Update(c, replaceMerge = "notAComponent"), "canonical native")
    expect_length(PlotOption(Update(c, TitleParams = NULL))$title, 0L)
    cleared_text <- PlotOption(Update(c, TitleParams = TitleParams(text = NULL)))
    expect_null(cleared_text$title$text)
    expect_identical(cleared_text$dataset, before$dataset)
    protected <- Lines(vi_prepare_data(d, list(source = list(id = "supplied-owner"))), x = "x", y = "a")
    kept <- PlotOption(Update(protected, TitleParams = TitleParams(text = NULL)))
    expect_match(kept$title$subtext, "supplied-owner", fixed = TRUE)
    expect_null(kept$title$text)
    expect_error(Update(protected, TitleParams = TitleParams(show = FALSE)), "source context")
})

test_that("plain World component updates keep retained and widget references current", {
    d <- data.table::data.table(t = c(0, 0, 1, 1), id = c("a", "b", "a", "b"), x = c("A", "B", "A", "B"),
        y = c(-0, 1, 2, 3))
    w <- World(d, list(Lines(d[t == 0], x = "x", y = "y"), Points(d[t == 0], x = "x", y = "y")), time = "t",
        keys = "id")
    before <- w$panels[[2L]]
    edited <- Update(w, view = 1L, LegendParams = NULL, AxisParams = AxisParams(
      axis = "y",
      min = -1,
      max = 4,
    ))
    option <- PlotOption(edited)[[1L]]
    expect_length(option$legend, 0L)
    axis <- .vi_config_components(option$yAxis)[[1L]]
    expect_equal(axis$min, -1)
    expect_equal(axis$max, 4)
    expect_identical(edited$panels[[2L]], before)
    expect_identical(PlotOption(edited$panels[[1L]]$chart), PlotOption(edited$panels[[1L]]$widget))
    restored <- Update(edited, view = 1L, LegendParams = LegendParams(id = "restored", show = TRUE))
    expect_equal(.vi_config_components(PlotOption(restored)[[1L]]$legend)[[1L]]$id, "restored")
    axis <- .vi_config_components(PlotOption(restored)[[1L]]$yAxis)[[1L]]
    expect_equal(axis$min, -1)
    f <- tempfile(fileext = ".rds")
    Save(restored, f)
    opened <- Open(f)
    expect_equal(PlotOption(opened), PlotOption(restored))
    expect_identical(opened$panels[[2L]]$chart$x$option$dataset$source, restored$panels[[2L]]$chart$x$option$dataset$source)
})

test_that("Live on a materialized World uses sparse frame style without duplicating supplied states",
    {
        d <- data.table::data.table(t = c(0, 0, 1, 1), id = c("a", "b", "a", "b"), x = c("A", "B", "A",
            "B"), y = c(-0, 1, 2, 3))
        w <- World(d, list(Lines(d[t == 0], x = "x", y = "y")), time = "t", keys = "id")
        player <- w$panels[[1L]]$widget
        session <- new.env()
        session$input <- list()
        session$ns <- identity
        session$sendCustomMessage <- function(type, message) session$wire <- message
        proxy <- Live("chart", session, chart = player)
        expect_null(proxy$frame_source)
        initial_wire <- player$jsHooks$render[[.vi_evolution_hook(player)]]$data$wire
        Update(proxy, LegendParams = NULL, AxisParams = AxisParams(
          axis = "y",
          min = -1,
          max = 4,
        ))
        message <- jsonlite::fromJSON(session$wire, simplifyVector = FALSE)$x
        expect_identical(message$op, "frame_style")
        expect_identical(message$collection, proxy$frame_collection)
        expect_false(any(c("widget", "spec", "dataset") %in% names(message)))
        expect_identical(proxy$frame_widget$jsHooks$render[[.vi_evolution_hook(proxy$frame_widget)]]$data$wire,
            initial_wire)
        expect_identical(proxy$frame_style_pending_sequence, proxy$sequence)
        expect_null(proxy$frame_source)
        expect_error(Update(proxy, LegendParams = LegendParams(show = TRUE)), "UPDATE_FRAME_CONTEXT")
    })

test_that("live empty OptionManager collections refuse before transport", {
    c <- Lines(data.table::data.table(x = c("A", "B"), y = c(1, 2)), x = "x", y = "y")
    session <- new.env()
    session$input <- list()
    session$ns <- identity
    session$sendCustomMessage <- function(...) stop("must refuse before transport")
    proxy <- Live("chart", session, chart = c)
    before <- proxy$sequence
    expect_error(Update(proxy, MediaParams = NULL), "UPDATE_OPTION_COLLECTION")
    expect_error(Update(proxy, MediaParams = MediaParams(ComponentsParams=ComponentsParams())), "UPDATE_OPTION_COLLECTION")
    expect_error(Update(proxy, OptionsParams = NULL), "UPDATE_OPTION_COLLECTION")
    expect_error(Update(proxy, OptionsParams = OptionsParams(ComponentsParams=ComponentsParams())), "UPDATE_OPTION_COLLECTION")
    expect_identical(proxy$sequence, before)
    expect_length(PlotOption(Update(c, MediaParams = MediaParams(ComponentsParams=ComponentsParams())))$media, 0L)
})

test_that("editable R persistence refuses HTML with current public guidance", {
    chart <- Lines(data.table::data.table(x = 1:2, y = c(-0, 1)), x = "x", y = "y")
    html <- tempfile(fileext = ".html")
    Save(chart, html)
    expect_error(Open(html), "Save(chart, 'chart.rds')", fixed = TRUE)
    editable <- tempfile(fileext = ".rds")
    Save(chart, editable)
    expect_identical(Open(editable)$prepared$data, chart$prepared$data)
})
