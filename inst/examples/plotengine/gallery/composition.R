library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"),
  Observed = c(24.0, 32.0, 29.0, 45.0, 48.0, 58.0, 54.0, 72.0, 68.0, 83.0, 91.0, 104.0),
  Comparison = c(27.0, 29.0, 36.0, 39.0, 47.0, 52.0, 61.0, 64.0, 76.0, 79.0, 94.0, 98.0)
)
print(data)

chart <- Areas(
  data,
  x = "Month",
  y = c("Observed", "Comparison"),
  theme = "nocturne",
  TitleParams = TitleParams(
    text = "Supplied series"
  )
)
support <- Bars(
  data,
  x = "Month",
  y = "Observed"
)
chart <- Display(
  list(main = chart, support = support),
  layout = "main main support",
  breakpoints = list("700" = c("main", "support")),
  row_height = 340
)
chart
