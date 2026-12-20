library(PlotEngine)
marks <- jsonlite::read_json("entry.json", simplifyVector = FALSE)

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
        if (row$type == "lines") return(SeriesParams(
            coordinateSystem="cartesian2d",
            data=row$data,
            LineStyleParams=LineStyleParams(color="#5893bb", opacity=0.62, width=0.85),
            type="lines"))
        SeriesParams(
            data=row$data,
            ItemStyleParams=ItemStyleParams(
                color=row$itemStyle$color,
                opacity=0.85,
                shadowBlur=row$itemStyle$shadowBlur,
                shadowColor=row$itemStyle$shadowColor),
            symbolSize=row$symbolSize,
            type="scatter")
    }))),
    width=1040,
    height=570,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(items=lapply(marks$graphic, function(row) {
        GraphicParams(
            silent=TRUE,
            StyleParams=StyleParams(
                align="left",
                fill=row$style$fill,
                font=row$style$font,
                text=row$style$text,
                verticalAlign="top"),
            type="text",
            x=row$x,
            y=row$y,
            z=100)
    }))),
    GridParams=GridParams(containLabel=FALSE, height=570, left=0, top=0, width=1040),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(max=1040, min=0, show=FALSE, type="value"),
    YAxisParams=YAxisParams(inverse=TRUE, max=570, min=0, show=FALSE, type="value"))
Export(chart, "entry-r")