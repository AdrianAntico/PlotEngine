test_that("native arrays preserve exact element types and literal aliases", {
    expect_equal(.pe_native(LineStyleParams(type = c(4, 2)))$type, c(4, 2))
    expect_error(Update(Lines(data.table::data.table(x = 1, y = 2), x = "x", y = "y"), LineStyleParams = LineStyleParams(type = "bad")),
        "not applicable")
    for (v in list(list("bad"), list(Inf), list(TRUE))) expect_error(LineStyleParams(type = v), "native|requires|union/array/tuple")
    expect_equal(unlist(.pe_native(BrushParams(toolbox = c("rect", "polygon")))$toolbox), c("rect", "polygon"))
    expect_error(BrushParams(toolbox = "invented"), "union/array/tuple")
    gradient <- AreaColorParams(type = "linear", x = 0, y = 0, x2 = 1, y2 = 0, global = FALSE, ColorStopsParams = ColorStopsParams(ComponentsParams=ComponentsParams(ColorStopsParams(offset = 0,
        color = "red"), ColorStopsParams(offset = 1, color = "blue"))))
    stop_color <- .pe_native(gradient)$colorStops[[2]]
    expect_equal(stop_color$color, "blue")
    expect_equal(stop_color$offset, 1)
    expect_error(AreaColorParams(ColorStopsParams = ColorStopsParams(ComponentsParams=ComponentsParams(TitleParams(text = "wrong object")))),
        "structurally compatible|union/array/tuple|matching")
})

test_that("native fixed tuples and pinned GL camera unions match Python", {
    expect_equal(.pe_native(DataZoomParams(SliderZoomParams = SliderZoomParams(rangeMode = c("value", "percent"))))[[1]]$rangeMode,
        list("value", "percent"))
    for (v in list("value", c("value", "percent", "value"), c("value", "bad"))) expect_error(DataZoomParams(SliderZoomParams = SliderZoomParams(rangeMode = v)),
        "union/array/tuple")
    control <- ViewControlParams(projection = "isometric", center = c(1, 2, 3), rotateSensitivity = c(0.5,
        1.5))
    expect_equal(.pe_native(control)$center, list(1, 2, 3))
    expect_equal(.pe_native(Grid3DParams(ViewControlParams = control))$viewControl$projection, "isometric")
    expect_error(ViewControlParams(projection = "invented"), "accepted values")
    expect_error(ViewControlParams(center = c(1, 2)), "union/array/tuple")
    expect_error(ViewControlParams(rotateSensitivity = c(1, 2, 3)), "union/array/tuple")
    expect_equal(.pe_native(RealisticMaterialParams(textureTiling = c(2, 3)))$textureTiling, c(2, 3))
    expect_error(Grid3DParams(boxWidth = "wrong"), "native declared types")
})

test_that("native typed records and easing literals match Python", {
    expect_equal(.pe_native(LegendParams(selected = list(A = TRUE, B = FALSE)))$selected, list(A = TRUE,
        B = FALSE))
    expect_error(LegendParams(selected = list(A = "yes")), "union/array/tuple")
    expect_equal(.pe_native(OptionParams(animationEasing = "cubicInOut"))$animationEasing, "cubicInOut")
    expect_error(OptionParams(animationEasing = "invented"), "accepted values")
    expect_equal(.pe_native(DataParams(type = "min"))$type, "min")
    expect_false(.pe_native(YAxisParams(boundaryGap = FALSE))$boundaryGap)
    expect_equal(.pe_native(AxisParams(axis = "y", boundaryGap = list(0, "10%")))$yAxis$boundaryGap, list(0, "10%"))
    expect_identical(names(.pe_native(LegendParams(selected = list()))$selected), character())
})

test_that("concrete generic line states construct update and reopen", {
    data <- data.table::data.table(x = c(1, 2), y = c(-0, 1))
    state <- EmphasisParams(focus = "series", LineStyleParams = LineStyleParams(width = "bolder"))
    c <- Lines(data, x = "x", y = "y", EmphasisParams = state)
    expect_equal(PlotOption(c)$series[[1]]$emphasis$lineStyle$width, "bolder")
    edited <- Update(c, SeriesParams = SeriesParams(target = "y", EmphasisParams = EmphasisParams(focus = "self")))
    expect_equal(PlotOption(edited)$series[[1]]$emphasis$focus, "self")
    expect_identical(edited$prepared$data, c$prepared$data)
    f <- tempfile(fileext = ".rds")
    Save(edited, f)
    expect_equal(PlotOption(Open(f)), PlotOption(edited))
})

test_that("native emphasis literal retains strict basis validation", {
    expect_silent(PlotEngine:::.vi_basis_refuse(PlotEngine:::vi_config_diagnose(list(series = list(list(emphasis = list(lineStyle = list(width = "bolder"))))))))
    for (value in list("invented", FALSE, Inf)) {
        expect_error(PlotEngine:::.vi_basis_refuse(PlotEngine:::vi_config_diagnose(list(series = list(list(emphasis = list(lineStyle = list(width = value))))))),
            "CONFIG_INVALID")
    }
    expect_error(Update(Lines(data.table::data.table(x = 1, y = 2), x = "x", y = "y"), LineStyleParams = LineStyleParams(width = "bolder")),
        "not applicable")
})

test_that("callback-containing objects and object arrays retain native shape", {
    label <- LabelParams(precision = "auto")
    expect_identical(PlotEngine:::.pe_native(AxisPointerParams(LabelParams = label))$label, list(precision = "auto"))
    expect_identical(PlotEngine:::.pe_native(AxisPointerParams(SeriesDataIndicesParams = SeriesDataIndicesParams(ComponentsParams=ComponentsParams())))$seriesDataIndices,
        list())
    item <- SeriesDataIndicesParams(seriesIndex = 0, dataIndex = 1, dataIndexInside = 1)
    expect_identical(PlotEngine:::.pe_native(AxisPointerParams(SeriesDataIndicesParams = SeriesDataIndicesParams(ComponentsParams=ComponentsParams(item))))$seriesDataIndices[[1]]$dataIndex,
        1)
    expect_error(Update(Lines(data.table::data.table(x = 1, y = 2), x = "x", y = "y"), AxisPointerParams = AxisPointerParams(SeriesDataIndicesParams = item)),
        "not applicable")
})

test_that("pinned browser stroke domains are closed", {
    expect_identical(.pe_native(LineStyleParams(cap = "round", join = "bevel")), list(cap = "round",
        join = "bevel"))
    expect_error(LineStyleParams(cap = "invented"), "accepted values")
    expect_error(LineStyleParams(join = "invented"), "accepted values")
})

test_that("source conditionals, intersections, dates and explicit clears preserve meaning", {
    expect_identical(.pe_native(SeriesParams(type = "bar", seriesLayoutBy = "row"))$seriesLayoutBy, "row")
    expect_error(SeriesParams(type = "bar", seriesLayoutBy = "invented"))
    cb <- htmlwidgets::JS("function(p){return 4;}")
    expect_identical(.pe_native(SeriesParams(type = "chord", symbolSizeJS = cb))$symbolSize, cb)
    expect_identical(.pe_native(TitleParams(coord = as.Date("2020-01-02")))$coord, "2020-01-02")
    expect_identical(.pe_native(TitleParams(coord = list(as.Date("2020-01-02"), NULL)))$coord, list("2020-01-02",
        NULL))
    expect_identical(.pe_native(TitleParams(text = NULL)), list(text = NULL))
    expect_identical(.pe_native(TitleParams()), stats::setNames(list(), character()))
    expect_identical(.pe_native(SeriesParams(animation = FALSE)), list(animation = FALSE))
    expect_error(SeriesParams(animation = "no"))
    expect_identical(.pe_native(SeriesParams(type = "bar3D", animationThreshold = 42))$animationThreshold,
        42)
    expect_error(SeriesParams(type = "bar3D", animationThreshold = "no"))
})

test_that("nested targeted states follow actual native series applicability", {
    d <- data.table::data.table(x = c("a", "b"), y = c(-0, 1), volume = c(2, 3))
    c <- Lines(d, x = "x", y = "y", layers = list(BarLayer(y = "volume", id = "volume")))
    before <- PlotOption(c)
    state <- EmphasisParams(LineStyleParams = LineStyleParams(width = 5))
    expect_error(Update(c, SeriesParams = SeriesParams(target = "volume", EmphasisParams = state)), "nested properties not applicable")
    after <- PlotOption(Update(c, SeriesParams = SeriesParams(target = "y", EmphasisParams = state)))
    expect_identical(after$series[[1]]$emphasis$lineStyle$width, 5)
    expect_identical(after$series[[2]], before$series[[2]])
    expect_identical(after$dataset, before$dataset)
    expect_identical(PlotOption(c), before)
})

test_that("recovered native array items preserve exact data through update and archive", {
    items <- ComponentsParams(DataParams(name = "A", value = -0, ItemStyleParams = ItemStyleParams(color = "#ff5500")),
        DataParams(name = "B", value = 1))
    c <- NativeChart(SeriesParams = SeriesParams(type = "bar", id = "native-bars", DataParams = DataParams(ComponentsParams = items)),
        XAxisParams = XAxisParams(type = "category", data = c("A", "B")),
        YAxisParams = YAxisParams(type = "value"))
    before <- PlotOption(c)
    edited <- Update(c, SeriesParams = SeriesParams(target = "native-bars", ItemStyleParams = ItemStyleParams(opacity = 0.6)))
    after <- PlotOption(edited)
    expect_identical(after$series[[1]]$data, before$series[[1]]$data)
    f <- tempfile(fileext = ".rds")
    Save(edited, f)
    reopened <- PlotOption(Open(f))
    for (i in seq_along(items$items)) expect_identical(writeBin(reopened$series[[1]]$data[[i]]$value, raw(),
        size = 8), writeBin(c(-0, 1)[[i]], raw(), size = 8))
    expect_error(SeriesParams(type = "bar", DataParams = DataParams(ComponentsParams=ComponentsParams(TitleParams(text = "wrong item")))))
})

test_that("native mapped visual channels have explicit fields and preserve science", {
    range <- InRangeParams(color = c("#112233", "#aabbcc"), opacity = c(0.2, 0.9))
    mapping <- VisualMapParams(min = 0, max = 1, InRangeParams = range)
    c <- NativeChart(SeriesParams = SeriesParams(type = "heatmap", id = "native-map", data = list(list(0,
        0, -0), list(1, 1, 1))), AxisParams = AxisParams(
          axis = c("x", "y"),
          type = "category",
          data = c(c("A", "B"), c("C", "D")),
        ), VisualMapParams = mapping)
    expect_identical(unlist(.vi_config_components(PlotOption(c)$visualMap)[[1]]$inRange$color), c("#112233",
        "#aabbcc"))
    before <- PlotOption(c)$series
    updated <- Update(c, VisualMapParams = VisualMapParams(InRangeParams = InRangeParams(color = c("#ff0000",
        "#0000ff"))))
    expect_identical(PlotOption(updated)$series, before)
    restyled <- Update(updated, theme = "studio")
    expect_identical(unlist(.vi_config_components(PlotOption(restyled)$visualMap)[[1]]$inRange$color),
        c("#ff0000", "#0000ff"))
    f <- tempfile(fileext = ".rds")
    Save(updated, f)
    expect_identical(PlotOption(Open(f))$series, before)
    expect_error(InRangeParams(opacity = c("low", "high")))
})

test_that("upstream open values are portable and native callbacks are client JavaScript", {
    c <- SeriesParams(type = "custom", data = list(list(0, NULL, 1), list(value = NULL)))
    expect_null(.pe_native(c)$data[[1]][[2]])
    expect_error(SeriesParams(type = "custom", data = list(list(Inf))))
    expect_error(SeriesParams(type = "custom", data = list(new.env())))
    wrapped <- TooltipParams(formatterJS = htmlwidgets::JS("function(){return \"value\";}"))
    expect_s3_class(.pe_native(GridParams(TooltipParams = wrapped))$tooltip$formatter, "JS_EVAL")
    expect_error(GridParams(tooltip = list(formatter = "bad bag")), "named Params constructor")
    expect_error(TooltipParams(formatter = function(x) x))
})

test_that("GL arrays and positive geometry dimensions preserve supplied values", {
    expect_equal(unlist(.pe_native(SeriesParams(type = "surface", dataShape = c(2, 3)))$dataShape), c(2,
        3))
    for (bad in list(2, c(2, 3, 4), c(0, 2), c(1.5, 2))) expect_error(SeriesParams(type = "surface",
        dataShape = bad))
    expect_equal(unlist(.pe_native(SeriesParams(type = "scatter3D", symbolSize = c(4, 6)))$symbolSize),
        c(4, 6))
    expect_identical(unlist(.pe_native(AreaStyleParams(color = c("#112233", "#aabbcc")))$color), c("#112233",
        "#aabbcc"))
    expect_error(SeriesParams(type = "scatter3D", symbolSize = list(4, "bad")))
})

test_that("native browser expressions stay explicit and unsafe for data-only export", {
    value <- ColorParams(imageJS = htmlwidgets::JS("document.createElement('canvas')"), `repeat` = "repeat")
    c <- NativeChart(SeriesParams = SeriesParams(type = "bar", id = "host-bars", data = c(1, 2)), XAxisParams = XAxisParams(type = "category", data = c("A", "B")),
    YAxisParams = YAxisParams(type = "value"), ItemStyleParams = ItemStyleParams(ColorParams = value))
    changed <- Update(c, ItemStyleParams = ItemStyleParams(ColorParams = value))
    expect_s3_class(PlotOption(changed)$series[[1]]$itemStyle$color$image, "JS_EVAL")
    expect_error(DataOnlyOption(changed))
    expect_error(AreaColorParams(image = new.env()))
    expect_identical(.pe_native(AreaColorParams(image = "literal-url"))$image, "literal-url")
})

test_that("native callback methods keep canonical property names", {
    expect_true("mapperJS" %in% names(formals(LinkParams)))
    expect_false("targetAxisInfo" %in% names(formals(LinkParams)))
    expect_true(all(c("projectJS", "unprojectJS", "streamJS") %in% names(formals(ProjectionParams))))
    expect_false(any(c("point", "outStream") %in% names(formals(ProjectionParams))))
    expect_false(any(c("ZRTextStyle", "PathStyle", "CallbackDataParamsStyle", "TooltipPositionCallbackParamsStyle") %in%
        getNamespaceExports("PlotEngine")))
    cb <- htmlwidgets::JS("function(v){return v;}")
    expect_identical(.pe_native(LinkParams(mapperJS = cb))$mapper, cb)
    expect_identical(.pe_native(ProjectionParams(projectJS = cb, unprojectJS = cb))$project, cb)
})

test_that("finite native mapped keys and supplied category values are typed", {
    axis <- AxisParams(
      axis = "x",
      type = "category",
      DataParams = DataParams(ComponentsParams=ComponentsParams(DataParams(value = 1))),
    )
    expect_identical(.pe_native(axis)$xAxis$data[[1]]$value, 1)
    legend <- LegendParams(ItemStyleParams = ItemStyleParams(color = "inherit", borderWidth = "auto"),
        LineStyleParams = LineStyleParams(width = "auto", color = "inherit"))
    expect_identical(.pe_native(legend)$itemStyle$borderWidth, "auto")
    formatter <- FormatterParams(year = "{yyyy}", MonthParams = MonthParams(day = "{dd}"))
    expect_identical(.pe_native(AxisLabelParams(FormatterParams = formatter))$formatter$month$day, "{dd}")
    expect_error(FormatterParams(year = 42))
    magic <- MagicTypeParams(OptionParams = OptionParams(NamedComponentsParams=NamedComponentsParams(names = "line", ComponentsParams = ComponentsParams(OptionParams(SeriesParams = SeriesParams(type = "line",
        smooth = TRUE))))), title = list(line = "Lines"))
    expect_true(.pe_native(magic)$option$line$series$smooth)
    expect_error(MagicTypeParams(title = list(invented = "No")))
    cb <- htmlwidgets::JS("function(event){return false;}")
    expect_identical(.pe_native(EnterFromParams(onclickJS = cb))$onclick, cb)
    expect_error(SeriesParams(type = "graphGL", center = c(0, 0)))
    expect_error(ForceAtlas2Params(initLayout = "random"))
})
