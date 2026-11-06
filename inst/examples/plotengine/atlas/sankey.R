library(PlotEngine)
library(data.table)
links <- data.table(
  source=c("dock","storage","storage","storage","roaster","kitchen","bar"),
  target=c("storage","roaster","kitchen","retail","bar","bar","counter"),
  value=c(12,8,6,3,7,5,9)
)
print(links)
chart <- Sankey(
  data = links,
  source = "source",
  target = "target",
  value = "value",
  theme = "copper"
)

print(formals(Sankey))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Crate flow", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE)
)
