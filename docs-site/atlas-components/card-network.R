library(PlotEngine)
marks <- jsonlite::read_json("card-network.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=ComponentsParams(SeriesParams(
        LinksParams=do.call(ComponentsParams, lapply(marks$links1, function(row) {
            if (!is.null(row$lineStyle)) {
                row$LineStyleParams <- do.call(LineStyleParams, row$lineStyle)
                row$lineStyle <- NULL
            }
            do.call(LinksParams, row)
        })),
        bottom=52,
        data=marks$series1,
        layout="none",
        left=83,
        right=81,
        top=95,
        type="graph")),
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
        subtext="Thicker links mean more NYC departures",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="Who served the West Coast?",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"))
Export(chart, "card-network-r")