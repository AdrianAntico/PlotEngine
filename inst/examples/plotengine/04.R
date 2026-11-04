library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

chart <- Lines(
  data,
  x = "Month",
  y = c("Revenue", "Forecast"),
  TitleStyle = TitleStyle(
    text = "Supplied observations",
    fontSize = 22
  ),
  LineStyle = LineStyle(
    width = 3,
    type = "solid",
    shadowBlur = 6
  ),
  LegendStyle = LegendStyle(
    orient = "horizontal",
    itemGap = 28
  ),
  TooltipStyle = TooltipStyle(
    trigger = "axis",
    confine = TRUE
  )
)
chart
