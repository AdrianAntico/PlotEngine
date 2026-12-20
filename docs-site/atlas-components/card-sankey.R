library(PlotEngine)
marks <- jsonlite::read_json("card-sankey.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(
        LinksParams=LinksParams(ComponentsParams=ComponentsParams(items=lapply(marks$links1, function(row) {
            LinksParams(source=row$source, target=row$target, value=row$value)
        }))),
        bottom=26,
        data=marks$series1,
        LabelParams=LabelParams(show=FALSE),
        layoutIterations=0,
        left=26,
        LineStyleParams=LineStyleParams(color="gradient", curveness=0.52, opacity=0.82),
        nodeGap=5,
        nodeWidth=11,
        right=137,
        top=92,
        type="sankey"))),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="left",
            fill="#ff5374",
            font="bold 16px Arial",
            text="Fossil 57.4%",
            verticalAlign="top"),
        type="text",
        x=355,
        y=143,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="left",
            fill="#54f4cf",
            font="bold 16px Arial",
            text="Renew. 33.8%",
            verticalAlign="top"),
        type="text",
        x=355,
        y=241,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="left",
            fill="#ffc75a",
            font="bold 16px Arial",
            text="Nuclear 8.8%",
            verticalAlign="top"),
        type="text",
        x=355,
        y=283,
        z=100))),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="Global generation   /   Ember and OWID",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="Fossil fuels still led in 2025",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"))
Export(chart, "card-sankey-r")