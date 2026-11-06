library(PlotEngine)
library(data.table)

data <- data.table(
  x = c("A", "B", "C", "D", "A", "B", "C", "D", "A", "B", "C", "D"),
  y = c("P1", "P1", "P1", "P1", "P2", "P2", "P2", "P2", "P3", "P3", "P3", "P3"),
  value = c(-0.0, 1.0000000000000002, 4.0, 2.0, 3.0, 7.0, 5.0, 1.0, 6.0, 2.0, 8.0, 4.0)
)
print(data)

chart <- Heatmap(
  data,
  x = "x",
  y = "y",
  value = "value",
  domain = c(-1.0, 9.0),
  theme = "aurora",
  TitleParams = TitleParams(
    text = "Read every supplied cell"
  )
)
chart
