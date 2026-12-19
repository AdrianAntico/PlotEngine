library(PlotEngine)
marks <- jsonlite::read_json("carbon.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=do.call(ComponentsParams, lapply(marks$series, function(row) {
        if (!is.null(row$lineStyle)) {
            row$LineStyleParams <- do.call(LineStyleParams, row$lineStyle)
            row$lineStyle <- NULL
        }
        do.call(SeriesParams, row)
    })),
    width=1040,
    height=531,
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
    GridParams=GridParams(containLabel=FALSE, height=531, left=0, top=0, width=1040),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(max=1040, min=0, show=FALSE, type="value"),
    YAxisParams=YAxisParams(inverse=TRUE, max=531, min=0, show=FALSE, type="value"))
Export(chart, "carbon-r")