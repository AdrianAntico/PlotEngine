library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "contrast-light"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
