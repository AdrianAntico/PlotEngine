display_data <- function() data.table::data.table(x = rep(1:2, 2), y = c(-0, 1, 3, 4), g = rep(c("a",
    "b"), each = 2))

test_that("DisplayParams is explicit on every original family and named variant", {
    expect_setequal(names(formals(DisplayParams)), c("type", "columns", "layout", "widths", "breakpoints",
        "ids", "gap", "min_column", "row_height", "aspects", "height", "label"))
    for (n in names(.pe_authority()$public_api$family_roles)) {
        f <- names(formals(get(n)))
        expect_true("DisplayParams" %in% f, info = n)
        expect_false("display" %in% f, info = n)
    }
    for (n in c("GroupedBars", "StackedBars", "StackedAreas", "StepLines", "SmoothLines")) expect_true("DisplayParams" %in%
        names(formals(get(n))))
})

test_that("typed displays preserve supplied values and persistence", {
    d <- display_data()
    for (n in c("Areas", "Lines", "Bars", "Points", "GroupedBars", "StackedBars", "StackedAreas", "StepLines",
        "SmoothLines")) {
        c <- do.call(get(n), list(data = d, x = "x", y = "y", group = "g", DisplayParams = DisplayParams(type = "grid",
            columns = 1, gap = 12)))
        expect_s3_class(c, "vi_board")
        expect_equal(c$columns, 1)
        expect_equal(c$layout_options$gap, 12)
        for (i in 1:2) expect_identical(serialize(c$panels[[i]]$chart$prepared$data$y, NULL), serialize(d$y[((i -
            1) * 2 + 1):(i * 2)], NULL))
        file <- tempfile(fileext = ".rds")
        Save(c, file)
        o <- Open(file)
        expect_equal(o$columns, 1)
        expect_equal(o$layout_options, c$layout_options)
    }
})

test_that("responsive typed records and targets use existing layouts", {
    c <- Areas(display_data(), "x", "y", group = "g", DisplayParams = DisplayParams(type = "grid", layout = c("a a",
        "b b"), widths = c(2, 1), breakpoints = ComponentsParams(DisplayBreakpointParams(max_width = 700,
        layout = c("a", "b"))), aspects = DisplayAspectParams(id = "a", ratio = 1.5)))
    expect_identical(c$layout_options$breakpoints[["700"]], c("a", "b"))
    expect_equal(c$layout_options$aspects$a, 1.5)
    updated <- Update(c, view = 1, title = "Targeted")
    expect_identical(updated$panels[[2]]$widget$elementId, c$panels[[2]]$widget$elementId)
    tabs <- Areas(display_data(), "x", "y", group = "g", DisplayParams = DisplayParams(type = "tabs",
        label = "Regions"))
    expect_identical(tabs$label, "Regions")
    expect_s3_class(Areas(display_data(), "x", "y", group = "g", DisplayParams = DisplayParams(type = "sections")),
        "vi_sections")
    expect_s3_class(Areas(display_data(), "x", "y", group = "g", DisplayParams = DisplayParams()), "vi_visualization")
})

test_that("obsolete anonymous, misspelled and ineffective display fields refuse", {
    d <- display_data()
    expect_error(Areas(d, "x", "y", group = "g", display = "grid"), "unused argument")
    expect_error(Areas(d, "x", "y", group = "g", DisplayParams = list(type = "grid")), "DisplayParams")
    expect_error(DisplayParams(type = "grid", colums = 1), "unused argument")
    expect_error(DisplayParams(type = "tabs", columns = 2), "spatial")
    expect_error(DisplayParams(type = "grid", columns = TRUE), "columns")
    expect_error(DisplayParams(type = "grid", gap = Inf), "gap")
    expect_error(DisplayParams(type = "grid", breakpoints = list(DisplayBreakpointParams(700L,
        c("a", "b")))), "Params")
    expect_error(DisplayParams(type = "grid", aspects = list(DisplayAspectParams("a", 1.5))),
        "Params")
    expect_error(DisplayParams(type = "grid", label = "ignored"), "label")
    expect_error(Areas(d, "x", "y", DisplayParams = DisplayParams(type = "grid")), "group")
    expect_error(Scene(data = d, DisplayParams = DisplayParams(type = "grid")), "does not support")
})
