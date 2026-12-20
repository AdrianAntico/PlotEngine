library(PlotEngine)
marks <- jsonlite::read_json("card-sankey.json", simplifyVector = FALSE)

labels <- marks$graphic

links1 <- marks$links1

chart <- NativeChart(
    SeriesParams=SeriesParams(
        type="sankey",
        LinksParams=LinksParams(
            source=perTarget(values=links1$source),
            target=perTarget(values=links1$target),
            value=perTarget(values=links1$value)
        ),
        bottom=26,
        data=marks$series1,
        LabelParams=LabelParams(show=FALSE),
        layoutIterations=0,
        left=26,
        LineStyleParams=LineStyleParams(color="gradient", curveness=0.52, opacity=0.82),
        nodeGap=5,
        nodeWidth=11,
        right=137,
        top=92
    ),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(
        type="text",
        x=355,
        y=labels$y,
        silent=TRUE,
        StyleParams=StyleParams(
            text=labels$text,
            align="left",
            fill=labels$fill,
            font="bold 16px Arial",
            verticalAlign="top"
        ),
        z=100
    ),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        text="Fossil fuels still led in 2025",
        itemGap=8,
        left=17,
        subtext="Global generation   /   Ember and OWID",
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
Export(chart, "card-sankey-r")