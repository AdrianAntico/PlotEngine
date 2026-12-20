library(PlotEngine)
marks <- jsonlite::read_json("card-heatmap.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(
        data=marks$series1,
        ItemStyleParams=ItemStyleParams(borderColor="#061328", borderWidth=1),
        type="heatmap"))),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(align="left", fill="#b5cbe8", font="bold 17px Arial", text="2000", verticalAlign="top"),
        type="text",
        x=25,
        y=292,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(align="right", fill="#b5cbe8", font="bold 17px Arial", text="2025", verticalAlign="top"),
        type="text",
        x=455,
        y=292,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="center",
            fill="#ffc75a",
            font="bold 16px Arial",
            text="0 to +1.5\u00b0C \u00b7 1951\u201380 base",
            verticalAlign="top"),
        type="text",
        x=240,
        y=292,
        z=100))),
    GridParams=GridParams(containLabel=FALSE, height=179, left=24, right=24, top=98),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="NASA   /   Jan\u2013Dec down each column",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="Warmer months stand out",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"),
    VisualMapParams=VisualMapParams(
        InRangeParams=InRangeParams(color=list("#172550", "#4554bb", "#bc4587", "#ff6541", "#ffe482")),
        max=1.5,
        min=0,
        show=FALSE),
    XAxisParams=XAxisParams(data=marks$xAxis1, max=NULL, min=NULL, show=FALSE, type="category"),
    YAxisParams=YAxisParams(data=marks$yAxis1, show=FALSE, type="category"))
Export(chart, "card-heatmap-r")