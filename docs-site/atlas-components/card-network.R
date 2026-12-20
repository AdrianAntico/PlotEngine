library(PlotEngine)
marks <- jsonlite::read_json("card-network.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(
        LinksParams=LinksParams(ComponentsParams=ComponentsParams(items=lapply(marks$links1, function(row) {
            LinksParams(
                LineStyleParams=LineStyleParams(color=row$lineStyle$color, curveness=0.12, opacity=0.85, width=row$lineStyle$width),
                source=row$source,
                target=row$target,
                value=row$value)
        }))),
        bottom=52,
        data=marks$series1,
        layout="none",
        left=83,
        right=81,
        top=95,
        type="graph"))),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="left",
            fill="#bed1e8",
            font="bold 16px Arial",
            text="2013   /   6\u201310 am and 5\u20139 pm windows",
            verticalAlign="top"),
        type="text",
        x=22,
        y=296,
        z=100))),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="Thicker links mean more NYC departures",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="Who served the West Coast?",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"))
Export(chart, "card-network-r")