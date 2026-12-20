library(PlotEngine)
marks <- jsonlite::read_json("solar.json", simplifyVector = FALSE)

labels <- marks$graphic

series <- marks$series

chart <- NativeChart(
    SeriesParams=SeriesParams(
        type="line",
        data=perTarget(values=series$data),
        LineStyleParams=LineStyleParams(
            color=perTarget(values=series$color),
            opacity=series$opacity,
            shadowBlur=series$shadowBlur,
            shadowColor=series$shadowColor,
            width=perTarget(values=series$width)
        ),
        showSymbol=FALSE
    ),
    width=1040,
    height=555,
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
    GridParams=GridParams(containLabel=FALSE, height=555, left=0, top=0, width=1040),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(type="value", max=1040, min=0, show=FALSE),
    YAxisParams=YAxisParams(type="value", inverse=TRUE, max=555, min=0, show=FALSE)
)
Export(chart, "solar-r")