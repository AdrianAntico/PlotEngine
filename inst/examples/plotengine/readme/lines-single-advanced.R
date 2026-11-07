library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Lines(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  theme = "editorial",
  LegendParams = LegendParams(
    itemGap = 28
  ),
  TooltipParams = TooltipParams(
    confine = TRUE
  ),
  DataZoomParams = list(
    DataZoomParams(
      type = "inside",
      filterMode = "none"
    ),
    DataZoomParams(
      type = "slider",
      filterMode = "none",
      bottom = 38
    )
  ),
  AxisParams = list(
    AxisParams(
      axis = "x",
      name = "Month"
    ),
    AxisParams(
      axis = "y",
      name = "Takings"
    )
  )
)

chart <- Update(
  chart,
  LegendParams = LegendParams(
    show = TRUE,
    left = "center",
    top = NULL,
    bottom = 8,
    orient = "horizontal"
  )
)
