library(PlotEngine)
marks <- jsonlite::read_json("card-bars.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(barWidth="74%", data=marks$series1, name="Late (%)", type="bar"))),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(align="left", fill="#b5cbe8", font="bold 17px Arial", text="Jan", verticalAlign="top"),
        type="text",
        x=25,
        y=292,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(align="right", fill="#b5cbe8", font="bold 17px Arial", text="Dec", verticalAlign="top"),
        type="text",
        x=455,
        y=292,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="center",
            fill="#54f4cf",
            font="bold 16px Arial",
            text="Sep low   21.5%",
            verticalAlign="top"),
        type="text",
        x=225,
        y=293,
        z=100))),
    GridParams=GridParams(containLabel=FALSE, height=179, left=24, right=24, top=98),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="New York   /   2013   /   \u226515 minutes late",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="July\u2019s 7 pm delay rate hit 52%",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="axis"),
    XAxisParams=XAxisParams(data=marks$xAxis1, max=NULL, min=NULL, show=FALSE, type="category"),
    YAxisParams=YAxisParams(max=55, min=0, show=FALSE, type="value"))
Export(chart, "card-bars-r")