library(PlotEngine)
library(data.table)
data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)
print(data)
chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)
chart <- Update(
  chart,
  series = series(
    target = "Revenue",
    lineStyle = lineStyle(
      width = 4
    )
  )
)
chart <- Update(
  chart,
  series = series(
    target = "Costs",
    lineStyle = lineStyle(
      width = 2
    )
  )
)
chart <- Update(
  chart,
  series = series(
    target = "Costs",
    lineStyle = lineStyle(
      type = "dashed"
    )
  )
)

print(PlotOption(chart))
