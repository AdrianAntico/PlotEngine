library(PlotEngine)
library(data.table)
tree <- data.table(
  id=c("root","drinks","food","espresso","tea","pastry","lunch"),
  parent=c(NA,"root","root","drinks","drinks","food","food"),
  value=c(240,90,80,40,28,32,36),
  label=c("Menu","Drinks","Food","Espresso","Tea","Pastry","Lunch")
)
print(tree)
chart <- PlotEngine::Treemap(
  data = tree,
  roots = c("root"),
  label = "label",
  TitleParams = PlotEngine::TitleParams(text = "Tree"),
  TooltipParams = PlotEngine::TooltipParams(formatter = "{b}: {c}")
)
