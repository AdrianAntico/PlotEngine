library(PlotEngine)

library(data.table)

candles_book <- data.table(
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
    "d12",
    "d13",
    "d14",
    "d15",
    "d16"
  ),
  open = c(
    10,
    11,
    10.5,
    12,
    11.2,
    12.8,
    12.2,
    13.5,
    13,
    14.2,
    13.6,
    15,
    14.4,
    14.8,
    15.2,
    14.6
  ),
  close = c(
    11,
    10.5,
    12,
    11.2,
    12.8,
    12.2,
    13.5,
    13,
    14.2,
    13.6,
    15,
    14.4,
    14.8,
    15.2,
    14.6,
    15.4
  ),
  low = c(
    9,
    10,
    10.2,
    10.8,
    11,
    11.6,
    12,
    12.4,
    12.8,
    13.1,
    13.4,
    14,
    14.1,
    14.4,
    14.2,
    14.3
  ),
  high = c(
    12,
    12,
    12.4,
    12.6,
    13.2,
    13.4,
    14,
    14.2,
    14.6,
    14.8,
    15.4,
    15.6,
    15.2,
    15.8,
    15.6,
    16
  ),
  book = c(
    "House",
    "House",
    "House",
    "House",
    "House",
    "House",
    "House",
    "House",
    "Guest",
    "Guest",
    "Guest",
    "Guest",
    "Guest",
    "Guest",
    "Guest",
    "Guest"
  )
)

print(candles_book)

chart <- Candles(
  data = candles_book,
  x = "day",
  TitleParams = TitleParams(
    text = "Sessions"
  ),
  group = "book",
  display = "grid"
)
