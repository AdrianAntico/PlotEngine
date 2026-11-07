library(PlotEngine)

library(data.table)

evo <- data.table(
  t = c(0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3),
  id = c(
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden"
  ),
  x = c(1, 2, 3, 1.4, 2.2, 3.1, 1.8, 2.5, 3.4, 2.2, 2.8, 3.6),
  y = c(12, 18, 9, 20, 16, 14, 28, 22, 18, 24, 30, 21)
)

print(evo)

chart <- World(
  evo,
  time = "t",
  keys = "id",
  interval = 1000,
  views = list(
    Points(
      data = evo,
      x = "x",
      y = "y",
      title = "Counter positions"
    )
  ),
  columns = 1
)
