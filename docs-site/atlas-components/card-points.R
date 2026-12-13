library(PlotEngine)
marks <- jsonlite::read_json("card-points.json", simplifyVector = FALSE)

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
        ItemStyleParams=ItemStyleParams(color="#51baff", opacity=0.72),
        name="Shallow",
        symbolSize=5,
        type="scatter"), SeriesParams(
        data=marks$series2,
        ItemStyleParams=ItemStyleParams(color="#ac87ff", opacity=0.72),
        name="Intermediate",
        symbolSize=6,
        type="scatter"), SeriesParams(
        data=marks$series3,
        ItemStyleParams=ItemStyleParams(color="#ff5374", opacity=0.72),
        name="Deep",
        symbolSize=7,
        type="scatter")),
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
        subtext="USGS   /   83.5% were less than 70 km deep",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="Most quakes were shallow",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"),
    XAxisParams=XAxisParams(max=8, min=5, show=FALSE, type="value"),
    YAxisParams=YAxisParams(inverse=TRUE, max=670, min=0, show=FALSE, type="value"))
Export(chart, "card-points-r")