library(PlotEngine)
marks <- jsonlite::read_json("card-lines.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(
        AreaStyleParams=AreaStyleParams(color="#ac87ff", opacity=0.11),
        data=marks$series1,
        LineStyleParams=LineStyleParams(color="#ac87ff", shadowBlur=6, shadowColor="#ac87ff", width=4),
        name="Nuclear",
        showSymbol=FALSE,
        smooth=0.25,
        type="line"), SeriesParams(
        AreaStyleParams=AreaStyleParams(color="#ffc75a", opacity=0.11),
        data=marks$series2,
        LineStyleParams=LineStyleParams(color="#ffc75a", shadowBlur=6, shadowColor="#ffc75a", width=4),
        name="Solar",
        showSymbol=FALSE,
        smooth=0.25,
        type="line"))),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="left",
            fill="#ffc75a",
            font="bold 18px Arial",
            text="Solar   2,779",
            verticalAlign="top"),
        type="text",
        x=24,
        y=291,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="right",
            fill="#ac87ff",
            font="bold 18px Arial",
            text="Nuclear   2,812",
            verticalAlign="top"),
        type="text",
        x=455,
        y=291,
        z=100))),
    GridParams=GridParams(containLabel=FALSE, height=179, left=24, right=24, top=98),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="Global electricity in TWh   /   2000\u201325",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="Solar nearly caught nuclear",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="axis"),
    XAxisParams=XAxisParams(data=marks$xAxis1, max=NULL, min=NULL, show=FALSE, type="category"),
    YAxisParams=YAxisParams(max=3100, min=0, show=FALSE, type="value"))
Export(chart, "card-lines-r")