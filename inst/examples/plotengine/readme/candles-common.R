library(PlotEngine)

library(data.table)

candles <- data.table(
  day = c(
    "d01",
    "d02",
    "d03",
    "d04",
    "d05",
    "d06",
    "d07",
    "d08",
    "d09",
    "d10",
    "d11",
    "d12"
  ),
  open = c(10, 11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15),
  close = c(11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15, 14.4),
  low = c(9, 10, 10.2, 10.8, 11, 11.6, 12, 12.4, 12.8, 13.1, 13.4, 14),
  high = c(12, 12, 12.4, 12.6, 13.2, 13.4, 14, 14.2, 14.6, 14.8, 15.4, 15.6)
)

print(candles)

chart <- Update(
  Candles(
    data = candles,
    x = "day",
    TitleParams = TitleParams(
      text = "Sessions"
    )
  ),
  AxisParams = list(
    AxisParams(
      axis = "y",
      name = "Price"
    )
  )
)
