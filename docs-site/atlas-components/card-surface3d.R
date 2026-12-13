library(PlotEngine)
marks <- jsonlite::read_json("card-surface3d.json", simplifyVector = FALSE)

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
        WireframeParams=WireframeParams(LineStyleParams=LineStyleParams(color="#071127", width=1.5), show=TRUE))),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=layers(GraphicParams, marks$graphic),
    Grid3DParams=Grid3DParams(
        boxDepth=100,
        boxHeight=72,
        boxWidth=175,
        show=FALSE,
        top=5,
        ViewControlParams=ViewControlParams(alpha=26, beta=-24, distance=234)),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="NYC 2013   /   Share leaving \u226515 min late",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="The evening delay ridge",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"),
    VisualMapParams=VisualMapParams(
        dimension=2,
        InRangeParams=InRangeParams(color=list("#4339cb", "#51baff", "#54f4cf", "#ffc75a", "#ff5374")),
        max=60,
        min=0,
        show=FALSE),
    XAxis3DParams=XAxis3DParams(max=21, min=6, show=FALSE, type="value"),
    YAxis3DParams=YAxis3DParams(max=12, min=1, show=FALSE, type="value"),
    ZAxis3DParams=ZAxis3DParams(max=65, min=0, show=FALSE, type="value"))
Export(chart, "card-surface3d-r")