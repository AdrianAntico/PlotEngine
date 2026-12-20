library(PlotEngine)
marks <- jsonlite::read_json("card-candles.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(
        data=marks$series1,
        ItemStyleParams=ItemStyleParams(borderColor="#54f4cf", borderColor0="#ff5374", color="#54f4cf", color0="#ff5374"),
        type="candlestick"))),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(align="left", fill="#b5cbe8", font="bold 17px Arial", text="2010", verticalAlign="top"),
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
            fill="#54f4cf",
            font="bold 17px Arial",
            text="2022   1.79% \u2192 3.88%",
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
        subtext="FRED   /   Jan to Dec and month-end range",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="10-year yields jumped in 2022",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="axis"),
    XAxisParams=XAxisParams(data=marks$xAxis1, max=NULL, min=NULL, show=FALSE, type="category"),
    YAxisParams=YAxisParams(max=5, min=0, show=FALSE, type="value"))
Export(chart, "card-candles-r")