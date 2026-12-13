library(PlotEngine)
marks <- jsonlite::read_json("card-network.json", simplifyVector = FALSE)

layers <- function(make, rows) {
    build <- function(x) {
        if (!is.null(x$lineStyle)) {
            x$LineStyleParams <- do.call(LineStyleParams, x$lineStyle)
            x$lineStyle <- NULL
        }
        if (!is.null(x$style)) {
            x$StyleParams <- do.call(StyleParams, x$style)
            x$style <- NULL
        }
        do.call(make, x)
    }
    do.call(ComponentsParams, lapply(rows, build))
}

chart <- NativeChart(
    SeriesParams=ComponentsParams(SeriesParams(
        LinksParams=layers(LinksParams, marks$links1),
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
    GraphicParams=layers(GraphicParams, marks$graphic),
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