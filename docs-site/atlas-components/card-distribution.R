library(PlotEngine)
marks <- jsonlite::read_json("card-distribution.json", simplifyVector = FALSE)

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
        barGap="-100%",
        barWidth="70%",
        data=marks$series1,
        ItemStyleParams=ItemStyleParams(borderRadius=list(5, 5, 0, 0), color="#51baff", opacity=0.85),
        name="Jan\u2013Mar",
        type="bar"), SeriesParams(
        barGap="-100%",
        barWidth="70%",
        data=marks$series2,
        ItemStyleParams=ItemStyleParams(borderRadius=list(5, 5, 0, 0), color="#ffc75a", opacity=0.85),
        name="Jul\u2013Sep",
        type="bar")),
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
        subtext="2025 daily highs   /   Days per 5\u00b0C bin",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="How hot was Central Park?",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="axis"),
    XAxisParams=XAxisParams(data=marks$xAxis1, max=NULL, min=NULL, show=FALSE, type="category"),
    YAxisParams=YAxisParams(max=55, min=0, show=FALSE, type="value"))
Export(chart, "card-distribution-r")