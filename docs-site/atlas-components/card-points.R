library(PlotEngine)
marks <- jsonlite::read_json("card-points.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(
        data=marks$series1,
        ItemStyleParams=ItemStyleParams(color="#51baff", opacity=0.72),
        name="Shallow",
        symbolSize=5,
        type="scatter"), SeriesParams(
        data=marks$series2,
        ItemStyleParams=ItemStyleParams(color="#ac87ff", opacity=0.72),
        name="Intermediate",
        symbolSize=6,
        type="scatter"), SeriesParams(
        data=marks$series3,
        ItemStyleParams=ItemStyleParams(color="#ff5374", opacity=0.72),
        name="Deep",
        symbolSize=7,
        type="scatter"))),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(align="left", fill="#b5cbe8", font="bold 17px Arial", text="M5", verticalAlign="top"),
        type="text",
        x=25,
        y=292,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(align="right", fill="#b5cbe8", font="bold 17px Arial", text="M8", verticalAlign="top"),
        type="text",
        x=455,
        y=292,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(align="right", fill="#ff5374", font="bold 16px Arial", text="670 km", verticalAlign="top"),
        type="text",
        x=448,
        y=250,
        z=100))),
    GridParams=GridParams(containLabel=FALSE, height=179, left=24, right=24, top=98),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="USGS   /   83.5% were less than 70 km deep",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="Most quakes were shallow",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"),
    XAxisParams=XAxisParams(max=8, min=5, show=FALSE, type="value"),
    YAxisParams=YAxisParams(inverse=TRUE, max=670, min=0, show=FALSE, type="value"))
Export(chart, "card-points-r")