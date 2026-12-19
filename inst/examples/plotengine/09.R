library(PlotEngine)

library(data.table)

data <- data.table(Month = c("Jan", "Feb", "Mar"), Revenue = c(100, 125, 140), Forecast = c(110, 130,
    150), Volume = c(10, 12, 14))

print(data)

chart <- Lines(data, x = "Month", y = c("Revenue", "Forecast"))

chart

support <- Bars(data, x = "Month", y = "Volume")

board <- Display(list(main = chart, support = support), columns = 3L, layout = c("main main support"),
    breakpoints = ComponentsParams(DisplayBreakpointParams(max_width = 700L, layout = c("main", "support"))))

board <- Update(board, view = "support", TitleParams = TitleParams(text = "Supplied volume"))

board
