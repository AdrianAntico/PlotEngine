library(PlotEngine)
marks <- jsonlite::read_json("card-calendar.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(coordinateSystem="calendar", data=marks$series1, type="heatmap"))),
    width=480,
    height=330,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    CalendarParams=CalendarParams(
        bottom=74,
        DayLabelParams=DayLabelParams(show=FALSE),
        ItemStyleParams=ItemStyleParams(borderColor="#071127", borderWidth=1),
        left=24,
        MonthLabelParams=MonthLabelParams(show=FALSE),
        range="2025",
        right=24,
        SplitLineParams=SplitLineParams(show=FALSE),
        top=110,
        YearLabelParams=YearLabelParams(show=FALSE)),
    GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="left",
            fill="#b5cbe8",
            font="bold 17px Arial",
            text="Jan   \u00b7   NOAA",
            verticalAlign="top"),
        type="text",
        x=25,
        y=292,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(align="right", fill="#b5cbe8", font="bold 17px Arial", text="Dec", verticalAlign="top"),
        type="text",
        x=455,
        y=292,
        z=100), GraphicParams(
        silent=TRUE,
        StyleParams=StyleParams(
            align="center",
            fill="#ffc75a",
            font="bold 16px Arial",
            text="\u22125\u00b0C \u2192 37\u00b0C",
            verticalAlign="top"),
        type="text",
        x=240,
        y=292,
        z=100))),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        itemGap=8,
        left=17,
        subtext="Central Park   /   Daily highs in 2025",
        SubtextStyleParams=SubtextStyleParams(color="#b5cbe8", fontSize=16, fontWeight="bold"),
        text="June 24 hit 37.2\u00b0C",
        TextStyleParams=TextStyleParams(color="#f2f8ff", fontSize=24, fontWeight="bold", textShadowBlur=0),
        top=11),
    ToolboxParams=ToolboxParams(show=FALSE),
    TooltipParams=TooltipParams(confine=TRUE, trigger="item"),
    VisualMapParams=VisualMapParams(
        InRangeParams=InRangeParams(color=list("#546dff", "#51baff", "#54f4cf", "#ffc75a", "#ff5374")),
        max=37.2,
        min=-5,
        show=FALSE))
Export(chart, "card-calendar-r")