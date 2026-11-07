library(PlotEngine)

library(data.table)

pie_desk <- data.table(
  name = c(
    "Espresso",
    "Tea",
    "Pastry",
    "Lunch",
    "Retail",
    "Other",
    "Espresso",
    "Tea",
    "Pastry",
    "Lunch",
    "Retail",
    "Other"
  ),
  n = c(40, 28, 18, 32, 10, 6, 46, 26, 23, 31, 12, 8),
  desk = c(
    "Front",
    "Front",
    "Front",
    "Front",
    "Front",
    "Front",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio"
  )
)

print(pie_desk)

chart <- Pie(
  data = pie_desk,
  label = "name",
  value = "n",
  TitleParams = TitleParams(
    text = "Counter mix"
  ),
  group = "desk",
  display = "grid",
  roseType = "area"
)
