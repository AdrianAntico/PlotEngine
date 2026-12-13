library(PlotEngine)
marks <- jsonlite::read_json("corridors-EWR-1000.json", simplifyVector = FALSE)

layers <- function(make, rows) {
    build <- function(x) {
        if (!is.null(x$itemStyle)) {
            x$ItemStyleParams <- do.call(ItemStyleParams, x$itemStyle)
            x$itemStyle <- NULL
        }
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
    SeriesParams=layers(SeriesParams, marks$series),
    width=1040,
    height=608,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=layers(GraphicParams, marks$graphic),
    GridParams=GridParams(containLabel=FALSE, height=608, left=0, top=0, width=1040),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(max=1040, min=0, show=FALSE, type="value"),
    YAxisParams=YAxisParams(inverse=TRUE, max=608, min=0, show=FALSE, type="value"))
Export(chart, "corridors-EWR-1000-r")