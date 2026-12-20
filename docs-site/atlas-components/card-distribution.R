library(PlotEngine)
marks <- jsonlite::read_json("card-distribution.json", simplifyVector = FALSE)

labels <- marks$graphic

chart <- NativeChart(
    SeriesParams=SeriesParams(
        ComponentsParams=ComponentsParams(
            SeriesParams(
                type="bar",
                name="Jan\u2013Mar",
                barGap="-100%",
                barWidth="70%",
                data=marks$series1,
                ItemStyleParams=ItemStyleParams(
                    borderRadius=list(5, 5, 0, 0),
                    color="#51baff",
                    opacity=0.85
                )
            ),
            SeriesParams(
                type="bar",
                name="Jul\u2013Sep",
                barGap="-100%",
                barWidth="70%",
                data=marks$series2,
                ItemStyleParams=ItemStyleParams(
                    borderRadius=list(5, 5, 0, 0),
                    color="#ffc75a",
                    opacity=0.85
                )
            )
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
        y=290,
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
        text="How hot was Central Park?",
        itemGap=8,
        left=17,
        subtext="2025 daily highs   /   Days per 5\u00b0C bin",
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
    YAxisParams=YAxisParams(type="value", max=55, min=0, show=FALSE)
)
Export(chart, "card-distribution-r")