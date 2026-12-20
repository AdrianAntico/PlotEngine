library(PlotEngine)
marks <- jsonlite::read_json("card-network.json", simplifyVector = FALSE)

links1 <- marks$links1

chart <- NativeChart(
    SeriesParams=SeriesParams(
        type="graph",
        LinksParams=LinksParams(
            LineStyleParams=LineStyleParams(
                color=perTarget(values=links1$color),
                curveness=0.12,
                opacity=0.85,
                width=perTarget(values=links1$width)
            ),
            source=perTarget(values=links1$source),
            target=perTarget(values=links1$target),
            value=perTarget(values=links1$value)
        ),
        bottom=52,
        data=marks$series1,
        layout="none",
        left=83,
        right=81,
        top=95
    ),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(
        type="text",
        x=perTarget(values=list(22)),
        y=296,
        silent=TRUE,
        StyleParams=StyleParams(
            text="2013   /   6\u201310 am and 5\u20139 pm windows",
            align="left",
            fill="#bed1e8",
            font="bold 16px Arial",
            verticalAlign="top"
        ),
        z=100
    ),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        text="Who served the West Coast?",
        itemGap=8,
        left=17,
        subtext="Thicker links mean more NYC departures",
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
Export(chart, "card-network-r")