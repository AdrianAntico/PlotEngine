library(PlotEngine)
library(data.table)
pie <- data.table(
  name=c("Espresso","Tea","Pastry","Lunch","Retail","Other"),
  n=c(86,54,41,63,22,14)
)
print(pie)
chart <- Pie(
  data = pie,
  label = "name",
  value = "n",
  theme = "nocturne"
)

print(formals(Pie))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Counter mix", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE)
)
