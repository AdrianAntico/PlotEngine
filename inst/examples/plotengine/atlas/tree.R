library(PlotEngine)
library(data.table)
org <- data.table(
  id=c("owner","drinks","food","espresso","tea","pastry","lunch"),
  parent=c(NA,"owner","owner","drinks","drinks","food","food"),
  label=c("Owner","Drinks lead","Food lead","Espresso bar","Tea station","Pastry bench","Lunch line"),
  value=c(1,1,1,4,2,3,5)
)
print(org)
chart <- Tree(
  data = org,
  id = "id",
  parent = "parent",
  label = "label",
  value = "value",
  theme = "ink"
)

print(formals(Tree))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Cafe roles", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE)
)
