library(PlotEngine)
marks <- jsonlite::read_json("worlds.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(items=lapply(marks$series, function(row) {
        if (row$type == "line") return(SeriesParams(
            data=row$data,
            LineStyleParams=LineStyleParams(
                color=row$lineStyle$color,
                opacity=row$lineStyle$opacity,
                shadowBlur=0,
                shadowColor=row$lineStyle$shadowColor,
                width=row$lineStyle$width),
            showSymbol=FALSE,
            type="line"))
        SeriesParams(
            data=row$data,
            ItemStyleParams=ItemStyleParams(color=row$itemStyle$color, opacity=0.62),
            symbolSize=4,
            type="scatter")
    }))),
    width=510,
    height=445,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(items=lapply(marks$graphic, function(row) {
        GraphicParams(
            silent=TRUE,
            StyleParams=StyleParams(
                align=row$style$align,
                fill=row$style$fill,
                font=row$style$font,
                text=row$style$text,
                verticalAlign="top"),
            type="text",
            x=row$x,
            y=row$y,
            z=100)
    }))),
    GridParams=GridParams(containLabel=FALSE, height=445, left=0, top=0, width=510),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(max=510, min=0, show=FALSE, type="value"),
    YAxisParams=YAxisParams(inverse=TRUE, max=445, min=0, show=FALSE, type="value"))
Export(chart, "worlds-r")