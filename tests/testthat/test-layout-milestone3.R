test_that("named bento spans and responsive placement preserve scientific children", {
    d <- data.table::data.table(id = letters[1:4], x = c(-0, 1 + 2^-52, 2, 3), y = c(2, NA, 4, 3), facet = c("A",
        "A", "B", "B"))
    a <- .pe_family_engines$Lines(data = d, x = "x", y = "y", title = "Signal")
    b <- .pe_family_engines$Points(data = d, x = "x", y = "y", title = "Relation")
    inner <- .pe_display_engine(first = a, second = b, columns = 2)
    w <- .pe_display_engine(main = a, support = inner, detail = b, layout = c("main main support", "main main detail"),
        widths = c(1, 1, 1), breakpoints = ComponentsParams(DisplayBreakpointParams(900L, c("main support",
            "main detail"))))
    expect_identical(vi_layout_inspect(w)$layout$ids, c("main", "support", "detail"))
    positions <- PlotEngine:::.vi_layout_diagram(w$layout_options$layout, w$layout_options$ids)$positions
    expect_equal(unname(positions$main), c(1, 1, 2, 2))
    r <- vi_relayout(w, layout = "main support detail", widths = NULL)
    expect_identical(r$panels[[1]]$chart, w$panels[[1]]$chart)
    expect_identical(w$layout_options$layout, c("main main support", "main main detail"))
    e <- vi_edit_view(w, list("support", "second"), title = "Changed")
    expect_identical(e$panels[[1]], w$panels[[1]])
    expect_identical(e$panels[[3]], w$panels[[3]])
    expect_identical(e$panels[[2]]$chart$panels[[1]], inner$panels[[1]])
    expect_equal(vi_plot_option(e$panels[[2]]$chart$panels[[2]]$chart)$title$text, "Changed")
    expect_equal(vi_plot_option(w$panels[[2]]$chart$panels[[2]]$chart)$title$text, "Relation")
    path <- tempfile(fileext = ".rds")
    vi_save(e, path)
    z <- vi_open(path)
    expect_identical(vi_layout_inspect(z), vi_layout_inspect(e))
    expect_identical(lapply(z$panels[[1]]$chart$prepared$data, serialize, NULL), lapply(d, serialize,
        NULL))
    html <- as.character(htmltools::as.tags(vi_board_html(z)))
    expect_match(html, "data-vi-panel")
    expect_match(html, "@container")
    shared <- vi_customize(w, title = "Shared")
    expect_equal(vi_plot_option(shared$panels[[1]]$chart)$title$text, "Shared")
    expect_equal(vi_plot_option(shared$panels[[2]]$chart$panels[[1]]$chart)$title$text, "Shared")
    expect_identical(shared$panels[[1]]$chart$prepared$data, a$prepared$data)
})

test_that("malformed placements refuse without blank successful panels", {
    d <- data.table::data.table(x = 1:3, y = 3:1)
    a <- .pe_family_engines$Lines(data = d, x = "x", y = "y")
    bad <- list(list(layout = c("main side", "main main")), list(layout = "main main"), list(layout = "main unknown"),
        list(layout = c("main side", "main")), list(widths = c(1, 2)), list(layout = "main side", widths = 1),
        list(layout = "main side", widths = c(1, Inf)), list(ids = c("x", "x")), list(gap = NaN), list(row_height = 10),
        list(breakpoints = ComponentsParams(DisplayBreakpointParams(900L, "main main"))))
    for (args in bad) expect_error(do.call(.pe_display_engine, c(list(main = a, side = a), args)), "VI_LAYOUT|CSS length")
    expect_error(vi_edit_view(.pe_display_engine(main = a), view = "absent", title = "no"), "VI_LAYOUT")
})

test_that("grouped display reuses observed partitions and layout ids", {
    d <- data.table::data.table(x = c(-0, 1 + 2^-52, 2, 3), y = c(2, 3, 4, NA), g = c("A", "A", "B",
        "B"))
    f <- .pe_family_engines$Lines(data = d, x = "x", y = "y", group = "g", display = list(type = "grid",
        columns = 2))
    expect_length(f$panels, 2)
    expect_equal(vi_layout_inspect(f)$layout$ids, c("A", "B"))
    expect_equal(sum(vapply(f$panels, function(p) nrow(p$chart$prepared$data), 1L)), 4)
    expect_identical(serialize(f$panels[[1]]$chart$prepared$data$x[1], NULL), serialize(-0, NULL))
    edited <- vi_edit_view(f, "A", title = "First")
    expect_s3_class(edited, "vi_board")
    expect_identical(vi_plot_option(edited$panels[[1]]$chart)$title$text, "First")
    expect_identical(vi_plot_option(edited$panels[[2]]$chart)$title$text, vi_plot_option(f$panels[[2]]$chart)$title$text)
})

test_that("legacy numeric leaf selectors traverse nested tabs inside named boards", {
    d <- data.table::data.table(x = 1:3, y = 3:1)
    a <- .pe_family_engines$Lines(data = d, x = "x", y = "y", title = "A")
    b <- .pe_family_engines$Points(data = d, x = "x", y = "y", title = "B")
    w <- .pe_display_engine(main = a, detail = vi_tabs(list(a, b)))
    e <- vi_edit_view(w, 3, title = "Last")
    expect_identical(e$panels[[1]], w$panels[[1]])
    expect_identical(e$panels[[2]]$chart$widgets[[1]], w$panels[[2]]$chart$widgets[[1]])
    expect_equal(e$panels[[2]]$chart$widgets[[2]]$x$option$title$text, "Last")
})

test_that("explicit aspect viewports preserve chart-owned axes", {
    d <- data.table::data.table(x = 1:3, y = 3:1)
    a <- .pe_family_engines$Lines(data = d, x = "x", y = "y")
    w <- .pe_display_engine(main = a, aspects = ComponentsParams(DisplayAspectParams("main", 1)))
    expect_identical(w$panels[[1]]$chart, a)
    expect_match(as.character(htmltools::as.tags(vi_board_html(w))), "aspect-ratio:1")
    expect_error(.pe_display_engine(main = a, aspects = ComponentsParams(DisplayAspectParams("absent",
        1))), "VI_LAYOUT")
})

test_that("live placement sends no scientific payload and retains native identities", {
    d <- data.table::data.table(x = 1:3, y = c(-0, 1 + 2^-52, 2))
    w <- .pe_display_engine(main = .pe_family_engines$Lines(data = d, x = "x", y = "y"), side = .pe_family_engines$Points(data = d,
        x = "x", y = "y"))
    messages <- list()
    session <- list(sendCustomMessage = function(type, message) messages[[length(messages) + 1]] <<- list(type = type,
        message = message), input = list())
    out <- vi_relayout(w, layout = "main main side", session = session)
    expect_identical(out$layout_id, w$layout_id)
    expect_identical(out$panels, w$panels)
    expect_identical(messages[[1]]$type, "vi-layout")
    expect_identical(messages[[1]]$message$panels, c("main", "side"))
    expect_false(any(c("option", "dataset", "series") %in% names(messages[[1]]$message)))
    expect_match(messages[[1]]$message$css, "span 2")
    expect_null(vi_layout_inspect(w, session = session))
    square <- vi_relayout(w, aspects = ComponentsParams(DisplayAspectParams("main", 1)), session = session)
    expect_identical(square$panels, w$panels)
    expect_identical(messages[[2]]$type, "vi-layout")
    expect_false(any(c("option", "dataset", "series") %in% names(messages[[2]]$message)))
    expect_length(messages, 2)
    html <- as.character(htmltools::as.tags(vi_board_html(out)))
    expect_match(html, w$layout_id, fixed = TRUE)
    expect_identical(out$panels[[1]]$chart$prepared$data, d)
})

test_that("nested live placement uses stable public paths", {
    d <- data.table::data.table(x = 1:3, y = 2:4)
    a <- .pe_family_engines$Lines(data = d, x = "x", y = "y")
    w <- .pe_display_engine(main = a, support = .pe_display_engine(first = a, second = a, columns = 2))
    messages <- list()
    session <- list(sendCustomMessage = function(type, message) messages[[length(messages) + 1]] <<- message)
    out <- vi_relayout(w, view = "support", columns = 1, gap = 12, session = session)
    expect_identical(out$panels[[1]], w$panels[[1]])
    expect_identical(out$panels[[2]]$widget$columns, 1L)
    expect_identical(out$panels[[2]]$widget$layout_options$gap, 12)
    expect_identical(messages[[1]]$id, w$panels[[2]]$widget$layout_id)
    expect_identical(out$panels[[2]]$widget$panels, w$panels[[2]]$widget$panels)
    expect_error(vi_relayout(w, view = "main", columns = 1, session = session), "VI_LAYOUT")
    expect_error(vi_relayout(w, view = "absent", columns = 1, session = session), "VI_LAYOUT")
    expect_length(messages, 1)
})
