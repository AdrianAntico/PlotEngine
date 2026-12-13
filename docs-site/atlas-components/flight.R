library(PlotEngine)
marks <- jsonlite::read_json("flight.json", simplifyVector = FALSE)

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
    SeriesParams=ComponentsParams(SeriesParams(data=marks$series1, symbol="rect", symbolSize=list(12, 18), type="scatter"), SeriesParams(data=marks$series2, symbol="rect", symbolSize=list(12, 18), type="scatter"), SeriesParams(data=marks$series3, symbol="rect", symbolSize=list(12, 18), type="scatter"), SeriesParams(data=marks$series4, symbol="rect", symbolSize=list(12, 18), type="scatter")),
    width=1040,
    height=512,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=layers(GraphicParams, marks$graphic),
    GridParams=GridParams(containLabel=FALSE, height=512, left=0, top=0, width=1040),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(max=1040, min=0, show=FALSE, type="value"),
    YAxisParams=YAxisParams(inverse=TRUE, max=512, min=0, show=FALSE, type="value"))
Export(chart, "flight-r")