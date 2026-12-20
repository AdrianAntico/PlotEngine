library(PlotEngine)
marks <- jsonlite::read_json("entry.json", simplifyVector = FALSE)

labels <- marks$graphic

series <- lapply(marks$series, function(row) {
    if (row$type == "line") return(SeriesParams(
        type="line",
        data=row$data,
        LineStyleParams=LineStyleParams(
            color=row$lineStyle$color,
            opacity=row$lineStyle$opacity,
            shadowBlur=0,
            shadowColor=row$lineStyle$shadowColor,
            width=row$lineStyle$width
        ),
        showSymbol=FALSE
    ))
    if (row$type == "lines") return(SeriesParams(
        type="lines",
        coordinateSystem="cartesian2d",
        data=row$data,
        LineStyleParams=LineStyleParams(color="#5893bb", opacity=0.62, width=0.85)
    ))
    SeriesParams(
        type="scatter",
        data=row$data,
        ItemStyleParams=ItemStyleParams(
            color=row$itemStyle$color,
            opacity=0.85,
            shadowBlur=row$itemStyle$shadowBlur,
            shadowColor=row$itemStyle$shadowColor
        ),
        symbolSize=row$symbolSize
    )
})

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(items=series)),
    width=1040,
    height=570,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(
        type="text",
        x=labels$x,
        y=labels$y,
        silent=TRUE,
        StyleParams=StyleParams(
            text=labels$text,
            align="left",
            fill=labels$fill,
            font=labels$font,
            verticalAlign="top"
        ),
        z=100
    ),
    GridParams=GridParams(containLabel=FALSE, height=570, left=0, top=0, width=1040),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(type="value", max=1040, min=0, show=FALSE),
    YAxisParams=YAxisParams(type="value", inverse=TRUE, max=570, min=0, show=FALSE)
)
Export(chart, "entry-r")