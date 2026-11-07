library(PlotEngine)

library(data.table)

boxes <- data.table(
  label = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
  lower = c(2, 2, 3, 8, 4, 1),
  q1 = c(3.5, 3, 4, 11, 9, 2),
  median = c(4.5, 3.5, 5.5, 13, 14, 3),
  q3 = c(6, 4.5, 7, 16, 21, 5),
  upper = c(9, 7, 11, 22, 36, 8)
)

outliers <- data.table(
  label = c("Espresso", "Retail"),
  value = c(12, 40)
)

print(boxes)

print(outliers)

chart <- Boxes(
  data = boxes,
  label = "label",
  lower = "lower",
  q1 = "q1",
  median = "median",
  q3 = "q3",
  upper = "upper",
  outliers = outliers,
  TitleParams = TitleParams(
    text = "Summaries"
  )
)
