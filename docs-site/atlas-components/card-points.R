library(PlotEngine)
marks <- jsonlite::read_json("card-points.json", simplifyVector = FALSE)

labels <- marks$graphic

series <- marks$series

chart <- NativeChart(
    SeriesParams=SeriesParams(
        type="scatter",
        name=series$name,
        data=perTarget(values=series$data),
        ItemStyleParams=ItemStyleParams(color=perTarget(values=series$color), opacity=0.72),
        symbolSize=perTarget(values=series$symbolSize)
    ),
    width=480,
    height=330,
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
    GridParams=GridParams(containLabel=FALSE, height=179, left=24, right=24, top=98),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        text="Most quakes were shallow",
        itemGap=8,
        left=17,
        subtext="USGS   /   83.5% were less than 70 km deep",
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
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"),
    XAxisParams=XAxisParams(type="value", max=8, min=5, show=FALSE),
    YAxisParams=YAxisParams(type="value", inverse=TRUE, max=670, min=0, show=FALSE)
)
Export(chart, "card-points-r")