library(PlotEngine)
marks <- jsonlite::read_json("card-pie.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(
        center=list(130, 190),
        data=marks$series1,
        LabelParams=LabelParams(show=FALSE),
        padAngle=2,
        radius=list(76, 101),
        type="pie"))),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="left",
            fill="#54f4cf",
            font="bold 17px Arial",
            text="Transit   4,796",
            verticalAlign="top"),
        type="text",
        x=250,
        y=122,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="left",
            fill="#51baff",
            font="bold 17px Arial",
            text="Radial velocity   1,168",
            verticalAlign="top"),
        type="text",
        x=250,
        y=172,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(align="left", fill="#ac87ff", font="bold 17px Arial", text="Other   99", verticalAlign="top"),
        type="text",
        x=250,
        y=222,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(align="center", fill="#f2f8ff", font="bold 30px Arial", text="79%", verticalAlign="top"),
        type="text",
        x=130,
        y=174,
        z=100))),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="NASA   /   6,063 exoplanets in this sample",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="Transits dominate discovery",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"))
Export(chart, "card-pie-r")