library(PlotEngine)
library(data.table)
nodes <- data.table(
  id=c("dock","storage","roaster","kitchen","bar","counter","retail"),
  label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail")
)
links <- data.table(
  source=c("dock","storage","storage","storage","roaster","kitchen","bar"),
  target=c("storage","roaster","kitchen","retail","bar","bar","counter"),
  value=c(12,8,6,3,7,5,9)
)
print(nodes)
print(links)
chart <- Network(
  data = nodes,
  relationships = links,
  theme = "aurora"
)

print(formals(Network))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Cafe routes", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE)
)
