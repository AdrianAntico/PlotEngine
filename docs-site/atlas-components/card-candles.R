library(PlotEngine)
marks <- jsonlite::read_json("card-candles.json", simplifyVector = FALSE)

layers <- function(make, rows) {
    build <- function(x) {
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
        data=marks$series1,
        ItemStyleParams=ItemStyleParams(borderColor="#54f4cf", borderColor0="#ff5374", color="#54f4cf", color0="#ff5374"),
        type="candlestick")),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=layers(GraphicParams, marks$graphic),
    GridParams=GridParams(containLabel=FALSE, height=179, left=24, right=24, top=98),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="FRED   /   Jan to Dec and month-end range",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="10-year yields jumped in 2022",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="axis"),
    XAxisParams=XAxisParams(data=marks$xAxis1, max=NULL, min=NULL, show=FALSE, type="category"),
    YAxisParams=YAxisParams(max=5, min=0, show=FALSE, type="value"))
Export(chart, "card-candles-r")