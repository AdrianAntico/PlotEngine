library(PlotEngine)
marks <- jsonlite::read_json("card-calendar.json", simplifyVector = FALSE)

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
    SeriesParams=ComponentsParams(SeriesParams(coordinateSystem="calendar", data=marks$series1, type="heatmap")),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    CalendarParams=CalendarParams(
        bottom=74,
        DayLabelParams=DayLabelParams(show=FALSE),
        ItemStyleParams=ItemStyleParams(borderColor="#071127", borderWidth=1),
        left=24,
        MonthLabelParams=MonthLabelParams(show=FALSE),
        range="2025",
        right=24,
        SplitLineParams=SplitLineParams(show=FALSE),
        top=110,
        YearLabelParams=YearLabelParams(show=FALSE)),
    GraphicParams=layers(GraphicParams, marks$graphic),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="Central Park   /   Daily highs in 2025",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="June 24 hit 37.2\u00b0C",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"),
    VisualMapParams=VisualMapParams(
        InRangeParams=InRangeParams(color=list("#546dff", "#51baff", "#54f4cf", "#ffc75a", "#ff5374")),
        max=37.2,
        min=-5,
        show=FALSE))
Export(chart, "card-calendar-r")