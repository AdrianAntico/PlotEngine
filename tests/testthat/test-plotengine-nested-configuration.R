test_that("nested native objects use structural source compatibility", {
    expect_equal(.pe_native(TitleParams(TextStyleParams = TextStyleParams(fontSize = 20)))$textStyle$fontSize,
        20)
    expect_equal(.pe_native(OptionParams(TitleParams = TitleParams(ComponentsParams=ComponentsParams(TitleParams(text = "A")))))$title[[1]]$text,
        "A")
    expect_error(TitleParams(TextStyleParams = TextStyleParams(data = "wrong object")), "unused argument|structurally compatible")
    expect_error(OptionParams(TitleParams = TitleParams(ComponentsParams=ComponentsParams(TitleParams(data = "wrong object")))), "unused argument|structurally compatible")
    expect_equal(.pe_native(TitleParams(TextStyleParams = TextStyleParams(color = "red")))$textStyle,
        list(color = "red"))
})
