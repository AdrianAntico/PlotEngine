library(PlotEngine)

d <- data.table::data.table(
    Month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"),
    Sales = c(38, 41, 46, 43, 54, 61, 67, 72, 60, 52, 65, 78),
    Plan = c(40, 42, 44, 46, 49, 52, 55, 58, 58, 58, 63, 70))

chart <- Lines(
    d, x="Month", y=c("Sales", "Plan"),
    LegendParams=LegendParams(show=FALSE),
    animation=FALSE,
    theme="nocturne",
    height=420,
    TitleParams=TitleParams(text="Monthly sales and plan · USD thousands"),
    ToolboxParams=ToolboxParams(show=FALSE))
Export(chart, "daily-sales-r")