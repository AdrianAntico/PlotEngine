library(PlotEngine)
marks <- jsonlite::read_json("card-lines.json", simplifyVector = FALSE)

labels <- marks$graphic

series <- marks$series

chart <- NativeChart(
    SeriesParams=SeriesParams(
        type="line",
        name=series$name,
        AreaStyleParams=AreaStyleParams(color=perTarget(values=series$color), opacity=0.11),
        data=perTarget(values=series$data),
        LineStyleParams=LineStyleParams(
            color=perTarget(values=series$lineStyleColor),
            shadowBlur=6,
            shadowColor=series$shadowColor,
            width=4
        ),
        showSymbol=FALSE,
        smooth=0.25
    ),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(
        type="text",
        x=labels$x,
        y=291,
        silent=TRUE,
        StyleParams=StyleParams(
            text=labels$text,
            align=labels$align,
            fill=labels$fill,
            font="bold 18px Arial",
            verticalAlign="top"
        ),
        z=100
    ),
    GridParams=GridParams(containLabel=FALSE, height=179, left=24, right=24, top=98),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        text="Solar nearly caught nuclear",
        itemGap=8,
        left=17,
        subtext="Global electricity in TWh   /   2000\u201325",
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
    YAxisParams=YAxisParams(type="value", max=3100, min=0, show=FALSE)
)
Export(chart, "card-lines-r")