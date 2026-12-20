library(PlotEngine)
marks <- jsonlite::read_json("card-treemap.json", simplifyVector = FALSE)

labels <- marks$graphic

chart <- NativeChart(
    SeriesParams=SeriesParams(
        type="treemap",
        bottom=54,
        BreadcrumbParams=BreadcrumbParams(show=FALSE),
        data=marks$series1,
        ItemStyleParams=ItemStyleParams(borderWidth=0, gapWidth=3),
        LabelParams=LabelParams(show=FALSE),
        left=23,
        nodeClick=FALSE,
        right=23,
        roam=FALSE,
        top=92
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
            font="bold 16px Arial",
            verticalAlign="top"
        ),
        z=100
    ),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        text="4.02 billion in two regions",
        itemGap=8,
        left=17,
        subtext="World Bank   /   2023 population by region",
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
Export(chart, "card-treemap-r")