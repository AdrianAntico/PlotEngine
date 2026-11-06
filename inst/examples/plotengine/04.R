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
  TitleParams = TitleParams(text = "Supplied observations", TextStyleParams = TextStyleParams(fontSize = 22)),
  LineStyleParams = LineStyleParams(
    width = 3,
    type = "solid",
    shadowBlur = 6
  ),
  LegendParams = LegendParams(
    orient = "horizontal",
    itemGap = 28
  ),
  TooltipParams = TooltipParams(
    trigger = "axis",
    confine = TRUE
  )
)
chart
