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
  TitleStyle = TitleStyle(
    text = "Rings",
    fontSize = 24
  ),
  TooltipStyle = TooltipStyle(confine = TRUE),
  center = c('50%', '60%'),
  radius = c('12%', '64%')
)
