library(PlotEngine)

library(data.table)

pie <- data.table(
  name = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
  n = c(86, 54, 41, 63, 22, 14)
)

print(pie)

chart <- Pie(
  data = pie,
  label = "name",
  value = "n",
  TitleParams = TitleParams(
    text = "Counter mix"
  ),
  SeriesParams = SeriesParams(radius = c("55%", "75%"))
)
