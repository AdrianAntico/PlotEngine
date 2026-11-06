library(PlotEngine)
library(data.table)

data <- data.table(
  id = c("a", "b", "c", "d", "e"),
  a = c(0.2, 0.4, 0.6, 0.15, 0.25),
  b = c(0.3, 0.2, 0.1, 0.6, 0.5),
  c = c(0.5, 0.4, 0.3, 0.25, 0.25)
)
print(data)

chart <- Ternary(
  data,
  a = "a",
  b = "b",
  c = "c",
  id = "id",
  labels = c("Alpha", "Beta", "Gamma"),
  theme = "copper",
  TitleParams = TitleParams(
    text = "Supplied compositions"
  )
)
chart
