library(PlotEngine)
marks <- jsonlite::read_json("card-treemap.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(
        bottom=54,
        BreadcrumbParams=BreadcrumbParams(show=FALSE),
        data=marks$series1,
        ItemStyleParams=ItemStyleParams(borderWidth=0, gapWidth=3),
        LabelParams=LabelParams(show=FALSE),
        left=23,
        nodeClick=FALSE,
        right=23,
        roam=FALSE,
        top=92,
        type="treemap"))),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="left",
            fill="#ac87ff",
            font="bold 16px Arial",
            text="East Asia & Pacific",
            verticalAlign="top"),
        type="text",
        x=24,
        y=292,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(align="right", fill="#4e5eda", font="bold 16px Arial", text="South Asia", verticalAlign="top"),
        type="text",
        x=450,
        y=292,
        z=100))),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="World Bank   /   2023 population by region",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="4.02 billion in two regions",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"))
Export(chart, "card-treemap-r")