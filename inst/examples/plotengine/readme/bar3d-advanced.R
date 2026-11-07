library(PlotEngine)

library(data.table)

bars3d <- data.table(
  x = c(0, 1, 2, 0, 1, 2),
  y = c(0, 0, 0, 1, 1, 1),
  z = c(2, 5, 3, 4, 1, 6),
  name = c("a", "b", "c", "d", "e", "f")
)

print(bars3d)

chart <- Bar3D(
  data = bars3d,
  x = "x",
  y = "y",
  z = "z",
  TitleParams = TitleParams(
    text = "Heights"
  ),
  theme = "editorial"
)
