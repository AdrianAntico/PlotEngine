library(PlotEngine)
marks <- jsonlite::read_json("card-treemap.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=ComponentsParams(SeriesParams(
        bottom=54,
        BreadcrumbParams=BreadcrumbParams(show=FALSE),
        data=marks$series1,
        ItemStyleParams=ItemStyleParams(borderWidth=0, gapWidth=3),
        LabelParams=LabelParams(show=FALSE),
        left=23,
        nodeClick=FALSE,
        right=23,
        roam=FALSE,
        top=92,
        type="treemap")),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=do.call(ComponentsParams, lapply(marks$graphic, function(row) {
        if (!is.null(row$style)) {
            row$StyleParams <- do.call(StyleParams, row$style)
            row$style <- NULL
        }
        do.call(GraphicParams, row)
    })),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="World Bank   /   2023 population by region",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="4.02 billion in two regions",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"))
Export(chart, "card-treemap-r")