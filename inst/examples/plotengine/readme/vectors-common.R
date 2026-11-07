library(PlotEngine)

library(data.table)

plane <- data.table(
  x = c(0, 0, 1, 1),
  y = c(0, 1, 0, 1),
  xend = c(1.4, 0.8, 2.2, 1.6),
  yend = c(0.6, 2, 0.4, 1.8)
)

print(plane)

chart <- Vectors(
  copy(plane)[, `:=`(id, c("a", "b", "c", "d"))],
  x = "x",
  y = "y",
  xend = "xend",
  yend = "yend",
  id = "id",
  TitleParams = TitleParams(
    text = "Vectors"
  )
)
