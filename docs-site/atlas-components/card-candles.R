library(PlotEngine)
marks <- jsonlite::read_json("card-candles.json", simplifyVector = FALSE)

labels <- marks$graphic

chart <- NativeChart(
    SeriesParams=SeriesParams(
        type="candlestick",
        data=marks$series1,
        ItemStyleParams=ItemStyleParams(
            borderColor="#54f4cf",
            borderColor0="#ff5374",
            color="#54f4cf",
            color0="#ff5374"
        )
    ),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(
        type="text",
        x=labels$x,
        y=292,
        silent=TRUE,
        StyleParams=StyleParams(
            text=labels$text,
            align=labels$align,
            fill=labels$fill,
            font="bold 17px Arial",
            verticalAlign="top"
        ),
        z=100
    ),
    GridParams=GridParams(containLabel=FALSE, height=179, left=24, right=24, top=98),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        text="10-year yields jumped in 2022",
        itemGap=8,
        left=17,
        subtext="FRED   /   Jan to Dec and month-end range",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        TextStyleParams=TextStyleParams(
            color="#f2f8ff",
            fontSize=24,
            fontWeight="bold",
            textShadowBlur=0
        ),
        top=11
    ),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="axis"),
    XAxisParams=XAxisParams(
        type="category",
        data=marks$xAxis1,
        max=NULL,
        min=NULL,
        show=FALSE
    ),
    YAxisParams=YAxisParams(type="value", max=5, min=0, show=FALSE)
)
Export(chart, "card-candles-r")