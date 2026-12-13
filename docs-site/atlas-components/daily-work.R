library(PlotEngine)

d <- data.table::data.table(
    Week = c(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12),
    Tickets = c(34, 42, 38, 55, 71, 89, 80, 58, 49, 39, 35, 28))

chart <- Areas(
    d, x="Week", y="Tickets",
    LegendParams=LegendParams(show=FALSE),
    animation=FALSE,
    theme="nocturne",
    height=420,
    TitleParams=TitleParams(text="Support backlog · open tickets at Friday close"),
    ToolboxParams=ToolboxParams(show=FALSE))
Export(chart, "daily-work-r")