library(PlotEngine)
library(data.table)
tree <- data.table(
  id=c("root","drinks","food","espresso","tea","pastry","lunch"),
  parent=c(NA,"root","root","drinks","drinks","food","food"),
  value=c(240,90,80,40,28,32,36),
  label=c("Menu","Drinks","Food","Espresso","Tea","Pastry","Lunch")
)
print(tree)
chart <- Sunburst(
  data = tree,
  roots = c("root"),
  label = "label",
  theme = "nocturne"
)

print(formals(Sunburst))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Rings", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE),
  SeriesParams = SeriesParams(center = c('50%', '60%'), radius = c('12%', '64%'))
)
