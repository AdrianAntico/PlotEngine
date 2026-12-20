library(PlotEngine)
marks <- jsonlite::read_json("power.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(
        LinksParams=LinksParams(ComponentsParams=ComponentsParams(items=lapply(marks$links1, function(row) {
            LinksParams(source=row$source, target=row$target, value=row$value)
        }))),
        bottom=38,
        data=marks$series1,
        draggable=FALSE,
        layoutIterations=0,
        left=96,
        LineStyleParams=LineStyleParams(color="gradient", curveness=0.56, opacity=0.8),
        nodeGap=26,
        nodeWidth=12,
        right=244,
        top=114,
        type="sankey"))),
    width="100%",
    height=625,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=3,
        left=16,
        subtext="31,772 TWh generated   /   Share by source group   /   Generation by source in TWh",
        SubtextStyleParams=SubtextStyleParams(color="#b2c9ef", fontFamily="Arial", fontSize=15),
        text="What powered the world in 2025?",
        TextStyleParams=TextStyleParams(color="#f0f7ff", fontFamily="Arial", fontSize=23),
        top=12),
    ToolboxParams=ToolboxParams(show=FALSE))
Export(chart, "power-r")