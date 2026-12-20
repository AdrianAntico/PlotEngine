library(PlotEngine)
marks <- jsonlite::read_json("card-surface3d.json", simplifyVector = FALSE)
delays <- data.table::as.data.table(lapply(marks$columns, unlist))

chart <- Surface3D(
    data=delays,
    x="hour",
    y="month",
    z="late_pct",
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(
        shading="color",
        WireframeParams=WireframeParams(LineStyleParams=LineStyleParams(color="#071127", width=1.5), show=TRUE)))),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="left",
            fill="#b5cbe8",
            font="bold 17px Arial",
            text="6 am \u2192 9 pm",
            verticalAlign="top"),
        type="text",
        x=25,
        y=292,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="right",
            fill="#b5cbe8",
            font="bold 17px Arial",
            text="Jan \u2192 Dec in depth",
            verticalAlign="top"),
        type="text",
        x=455,
        y=292,
        z=100))),
    Grid3DParams=Grid3DParams(
        bottom=0,
        boxDepth=100,
        boxHeight=72,
        boxWidth=175,
        environment="#071127",
        left=0,
        right=0,
        show=FALSE,
        top=5,
        ViewControlParams=ViewControlParams(alpha=26, beta=-24, center=list(0, 0, 0), distance=234)),
    LegendParams=LegendParams(show=FALSE),
    MediaParams=MediaParams(
        OptionParams=OptionParams(
            Grid3DParams=Grid3DParams(
                bottom=0,
                boxDepth=100,
                boxHeight=72,
                boxWidth=175,
                environment="#071127",
                left=0,
                right=0,
                show=FALSE,
                top=5,
                ViewControlParams=ViewControlParams(alpha=26, beta=-24, center=list(0, 0, 0), distance=234))),
        QueryParams=QueryParams(maxWidth=480)),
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
        InRangeParams=InRangeParams(color=list("#4339cb", "#51baff", "#54f4cf", "#ffc75a", "#ff5374")),
        show=FALSE),
    XAxis3DParams=XAxis3DParams(max=21, min=6, show=FALSE, type="value"),
    YAxis3DParams=YAxis3DParams(max=12, min=1, show=FALSE, type="value"),
    ZAxis3DParams=ZAxis3DParams(max=65, min=0, show=FALSE, type="value"))
Export(chart, "card-surface3d-r")