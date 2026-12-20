library(PlotEngine)
marks <- jsonlite::read_json("card-pie.json", simplifyVector = FALSE)

labels <- marks$graphic

chart <- NativeChart(
    SeriesParams=SeriesParams(
        type="pie",
        center=list(130, 190),
        data=marks$series1,
        LabelParams=LabelParams(show=FALSE),
        padAngle=2,
        radius=list(76, 101)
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
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        text="Transits dominate discovery",
        itemGap=8,
        left=17,
        subtext="NASA   /   6,063 exoplanets in this sample",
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
    TooltipParams=TooltipParams(confine=TRUE, trigger="item")
)
Export(chart, "card-pie-r")