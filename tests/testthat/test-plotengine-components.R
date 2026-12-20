test_that("typed root components support independent native instances", {
    d <- data.table::data.table(x = c("A", "B"), a = c(1, 2), b = c(3, 4))
    c <- Lines(d, x = "x", y = c("a", "b"), TitleParams = TitleParams(ComponentsParams=ComponentsParams(TitleParams(id = "heading",
        text = "Main", subtext = "Source: unspecified; currentness: unknown"), TitleParams(id = "note",
        text = "Supplied observations", top = 32))), LegendParams = LegendParams(ComponentsParams=ComponentsParams(LegendParams(id = "first",
        data = "a"), LegendParams(id = "second", data = "b", bottom = 8))))
    o <- PlotOption(c)
    expect_identical(vapply(o$title, `[[`, "", "id"), c("heading", "note"))
    expect_identical(vapply(o$legend, `[[`, "", "id"), c("first", "second"))
    changed <- Update(c, TitleParams = TitleParams(ComponentsParams=ComponentsParams(TitleParams(id = "note", text = "Revised note"))))
    expect_equal(PlotOption(changed)$title[[1L]], o$title[[1L]])
    expect_equal(PlotOption(changed)$title[[2L]]$text, "Revised note")
    expect_identical(changed$prepared$data, c$prepared$data)
    added <- Update(changed, TitleParams = TitleParams(ComponentsParams=ComponentsParams(TitleParams(id = "third", text = "Extra note"))))
    expect_equal(vapply(PlotOption(added)$title, `[[`, "", "id"), c("heading", "note", "third"))
    expect_equal(PlotOption(added)$title[1:2], PlotOption(changed)$title)
    f <- tempfile(fileext = ".rds")
    Save(changed, f)
    expect_equal(PlotOption(Open(f)), PlotOption(changed))
    expect_error(Update(changed, TitleParams = TitleParams(ComponentsParams=ComponentsParams(TitleParams(id = "heading", subtext = NULL)))),
        "source context")
})

test_that("ambiguous flattening keeps canonical typed native hierarchy", {
    expect_true(all(c("BaseOptionParams", "OptionsParams") %in% names(formals(Lines))))
    expect_false("option" %in% names(formals(Lines)))
    d <- data.table::data.table(x = c("A", "B"), a = c(1, 2))
    c <- Lines(d, x = "x", y = "a", BaseOptionParams = BaseOptionParams(animation = FALSE), OptionsParams = OptionsParams(ComponentsParams=ComponentsParams(OptionsParams(TitleParams = TitleParams(text = "State")))),
        MediaParams = MediaParams(QueryParams = QueryParams(maxWidth = 420), OptionParams = OptionParams(TitleParams = TitleParams(text = "Narrow"))))
    o <- PlotOption(c)
    expect_identical(o$baseOption$animation, FALSE)
    expect_equal(o$options[[1L]]$title$text, "State")
    expect_equal(o$media[[1L]]$query$maxWidth, 420)
    expect_equal(o$media[[1L]]$option$title$text, "Narrow")
    expect_error(Lines(d, x = "x", y = "a", BaseOptionParams = list(title = list(text = "Opaque"))),
        "matching BaseOptionParams")
    expect_error(Lines(d, x = "x", y = "a", TextStyleParams = list(TextStyleParams(fontSize = 18))),
        "TextStyleParams")
    expect_error(Lines(d, x = "x", y = "a", OptionsParams = OptionsParams(ComponentsParams=ComponentsParams(OptionsParams(SeriesParams = SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(type = "line",
        data = c(99, 100)))))))), "cannot replace admitted")
})

test_that("constructor stack remains an admitted role after reopening", {
    d <- data.table::data.table(x = c("A", "B"), a = c(1, 2), b = c(3, 4))
    c <- Areas(d, x = "x", y = c("a", "b"), SeriesParams = SeriesParams(stack = "total", stackStrategy = "all"), TitleParams = TitleParams(ComponentsParams=ComponentsParams(TitleParams(id = "main",
        text = "Stack"), TitleParams(id = "note", text = "Supplied measures"))))
    f <- tempfile(fileext = ".rds")
    Save(c, f)
    expect_equal(PlotOption(Open(f)), PlotOption(c))
    expect_equal(vapply(PlotOption(c)$series, `[[`, "", "stack"), c("total", "total"))
    expect_equal(vapply(PlotOption(c)$series, `[[`, "", "stackStrategy"), c("all", "all"))
})
