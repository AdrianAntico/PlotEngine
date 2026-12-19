library(PlotEngine)
marks <- jsonlite::read_json("worlds.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=do.call(ComponentsParams, lapply(marks$series, function(row) {
        if (!is.null(row$itemStyle)) {
            row$ItemStyleParams <- do.call(ItemStyleParams, row$itemStyle)
            row$itemStyle <- NULL
        }
        if (!is.null(row$lineStyle)) {
            row$LineStyleParams <- do.call(LineStyleParams, row$lineStyle)
            row$lineStyle <- NULL
        }
        do.call(SeriesParams, row)
    })),
    width=510,
    height=445,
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
    GridParams=GridParams(containLabel=FALSE, height=445, left=0, top=0, width=510),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(max=510, min=0, show=FALSE, type="value"),
    YAxisParams=YAxisParams(inverse=TRUE, max=445, min=0, show=FALSE, type="value"))
Export(chart, "worlds-r")