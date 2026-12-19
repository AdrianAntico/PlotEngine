library(PlotEngine)

library(data.table)

data <- data.table(Month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov",
    "Dec"), Observed = c(24, 32, 29, 45, 48, 58, 54, 72, 68, 83, 91, 104), Comparison = c(27, 29, 36,
    39, 47, 52, 61, 64, 76, 79, 94, 98))

print(data)

chart <- Areas(data, x = "Month", y = c("Observed", "Comparison"), theme = "nocturne", TitleParams = TitleParams(text = "Supplied series"))

support <- Bars(data, x = "Month", y = "Observed")

chart <- Display(list(main = chart, support = support), layout = "main main support", breakpoints = ComponentsParams(DisplayBreakpointParams(max_width = 700L,
    layout = c("main", "support"))), row_height = 340)

chart
