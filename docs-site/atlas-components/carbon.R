library(PlotEngine)
marks <- jsonlite::read_json("carbon.json", simplifyVector = FALSE)

labels <- marks$graphic

series <- marks$series

chart <- NativeChart(
    SeriesParams=SeriesParams(
        type="line",
        data=perTarget(values=series$data),
        LineStyleParams=LineStyleParams(
            color=perTarget(values=series$color),
            opacity=series$opacity,
            shadowBlur=0,
            shadowColor=series$shadowColor,
            width=perTarget(values=series$width)
        ),
        showSymbol=FALSE
    ),
    width=1040,
    height=531,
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
            align=labels$align,
            fill=labels$fill,
            font=labels$font,
            verticalAlign="top"
        ),
        z=100
    ),
    GridParams=GridParams(containLabel=FALSE, height=531, left=0, top=0, width=1040),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(type="value", max=1040, min=0, show=FALSE),
    YAxisParams=YAxisParams(type="value", inverse=TRUE, max=531, min=0, show=FALSE)
)
Export(chart, "carbon-r")