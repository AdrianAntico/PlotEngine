library(PlotEngine)

library(data.table)

boxes_lab <- data.table(
  label = c(
    "Espresso",
    "Tea",
    "Pastry",
    "Lunch",
    "Espresso",
    "Tea",
    "Pastry",
    "Lunch"
  ),
  lower = c(2, 2, 3, 8, 2.2, 1.8, 3.4, 7.5),
  q1 = c(3.5, 3, 4, 11, 3.8, 2.8, 4.4, 10.5),
  median = c(4.5, 3.5, 5.5, 13, 4.8, 3.6, 5.8, 12.4),
  q3 = c(6, 4.5, 7, 16, 6.4, 4.6, 7.4, 15.2),
  upper = c(9, 7, 11, 22, 9.2, 6.8, 11.5, 21),
  lab = c(
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Evening",
    "Evening",
    "Evening",
    "Evening"
  )
)

print(boxes_lab)

chart <- Boxes(
  data = boxes_lab,
  label = "label",
  lower = "lower",
  q1 = "q1",
  median = "median",
  q3 = "q3",
  upper = "upper",
  TitleParams = TitleParams(
    text = "Summaries"
  ),
  group = "lab",
  display = "grid"
)
