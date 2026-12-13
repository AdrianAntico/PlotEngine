library(PlotEngine)
marks <- jsonlite::read_json("terrain.json", simplifyVector = FALSE)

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
        shading="color",
        type="surface",
        WireframeParams=WireframeParams(LineStyleParams=LineStyleParams(color="#071a3e", width=1), show=TRUE))),
    width=1040,
    height=526,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=layers(GraphicParams, marks$graphic),
    Grid3DParams=Grid3DParams(
        boxDepth=94,
        boxHeight=85,
        boxWidth=290,
        show=FALSE,
        ViewControlParams=ViewControlParams(alpha=28, beta=14, distance=225)),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    VisualMapParams=VisualMapParams(
        dimension=2,
        InRangeParams=InRangeParams(
            color=list("#3131a1", "#416bfa", "#26c9f0", "#44f6ca", "#dcf665", "#ffaf40", "#ff547c")),
        max=6,
        min=0,
        seriesIndex=0,
        show=FALSE),
    XAxis3DParams=XAxis3DParams(max=83, min=0, show=FALSE, type="value"),
    YAxis3DParams=YAxis3DParams(max=10, min=0, show=FALSE, type="value"),
    ZAxis3DParams=ZAxis3DParams(max=6, min=0, show=FALSE, type="value"))
Export(chart, "terrain-r")