library(PlotEngine)

d <- data.table::data.table(
    Category = c("Rent", "Food", "Travel", "Utilities", "Health", "Other"),
    Dollars = c(1560, 530, 315, 235, 190, 150))

chart <- Bars(
    d, x="Category", y="Dollars",
    LegendParams=LegendParams(show=FALSE),
    animation=FALSE,
    theme="nocturne",
    height=420,
    TitleParams=TitleParams(text="Household expenses · USD per month"),
    ToolboxParams=ToolboxParams(show=FALSE))
Export(chart, "daily-spend-r")