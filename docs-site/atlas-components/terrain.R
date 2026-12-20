library(PlotEngine)
marks <- jsonlite::read_json("terrain.json", simplifyVector = FALSE)

labels <- marks$graphic

chart <- NativeChart(
    SeriesParams=SeriesParams(
        type="surface",
        data=marks$series1,
        shading="color",
        WireframeParams=WireframeParams(
            LineStyleParams=LineStyleParams(color="#071a3e", width=1),
            show=TRUE
        )
    ),
    width=1040,
    height=526,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(
        type="text",
        x=labels$x,
        y=labels$y,
        silent=TRUE,
        StyleParams=StyleParams(
            text=labels$text,
            align=labels$align,
            fill=labels$fill,
            font=labels$font,
            verticalAlign="top"
        ),
        z=100
    ),
    Grid3DParams=Grid3DParams(
        boxDepth=94,
        boxHeight=85,
        boxWidth=290,
        show=FALSE,
        ViewControlParams=ViewControlParams(alpha=28, beta=14, distance=225)
    ),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    VisualMapParams=VisualMapParams(
        dimension=2,
        InRangeParams=InRangeParams(
            color=list("#3131a1", "#416bfa", "#26c9f0", "#44f6ca", "#dcf665", "#ffaf40", "#ff547c")
        ),
        max=6,
        min=0,
        seriesIndex=0,
        show=FALSE
    ),
    XAxis3DParams=XAxis3DParams(type="value", max=83, min=0, show=FALSE),
    YAxis3DParams=YAxis3DParams(type="value", max=10, min=0, show=FALSE),
    ZAxis3DParams=ZAxis3DParams(type="value", max=6, min=0, show=FALSE)
)
Export(chart, "terrain-r")