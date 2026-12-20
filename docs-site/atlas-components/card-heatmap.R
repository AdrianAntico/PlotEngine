library(PlotEngine)
marks <- jsonlite::read_json("card-heatmap.json", simplifyVector = FALSE)

labels <- marks$graphic

chart <- NativeChart(
    SeriesParams=SeriesParams(
        type="heatmap",
        data=marks$series1,
        ItemStyleParams=ItemStyleParams(borderColor="#061328", borderWidth=1)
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
            font=labels$font,
            verticalAlign="top"
        ),
        z=100
    ),
    GridParams=GridParams(containLabel=FALSE, height=179, left=24, right=24, top=98),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        text="Warmer months stand out",
        itemGap=8,
        left=17,
        subtext="NASA   /   Jan\u2013Dec down each column",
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
    VisualMapParams=VisualMapParams(
        InRangeParams=InRangeParams(
            color=list("#172550", "#4554bb", "#bc4587", "#ff6541", "#ffe482")
        ),
        max=1.5,
        min=0,
        show=FALSE
    ),
    XAxisParams=XAxisParams(
        type="category",
        data=marks$xAxis1,
        max=NULL,
        min=NULL,
        show=FALSE
    ),
    YAxisParams=YAxisParams(type="category", data=marks$yAxis1, show=FALSE)
)
Export(chart, "card-heatmap-r")