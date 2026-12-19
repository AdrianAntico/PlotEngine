library(PlotEngine)
marks <- jsonlite::read_json("card-sankey.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=ComponentsParams(SeriesParams(
        LinksParams=do.call(ComponentsParams, lapply(marks$links1, function(row) {
            do.call(LinksParams, row)
        })),
        bottom=26,
        data=marks$series1,
        LabelParams=LabelParams(show=FALSE),
        layoutIterations=0,
        left=26,
        LineStyleParams=LineStyleParams(color="gradient", curveness=0.52, opacity=0.82),
        nodeGap=5,
        nodeWidth=11,
        right=137,
        top=92,
        type="sankey")),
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
        subtext="Global generation   /   Ember and OWID",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="Fossil fuels still led in 2025",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"))
Export(chart, "card-sankey-r")