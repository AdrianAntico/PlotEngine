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
  sales,
  x = "month",
  y = "amount",
  keys = "month"
)

chart <- Update(
  chart,
  TitleParams = TitleParams(
    text = "Revised takings"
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
  ),
  DataZoomParams = list(
    DataZoomParams(
      type = "inside",
      start = 0,
      end = 60
    ),
    DataZoomParams(
      type = "slider",
      start = 0,
      end = 60
    )
  )
)

folder <- tempfile()

dir.create(
  folder
)

archive <- file.path(
  folder,
  "amounts.rds"
)

Save(
  chart,
  archive
)

chart <- Open(
  archive
)

chart <- Update(
  chart,
  TitleParams = TitleParams(
    text = "After reopen"
  )
)

Export(
  chart,
  file.path(
    folder,
    "amounts"
  )
)
