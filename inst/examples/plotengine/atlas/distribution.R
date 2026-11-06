library(PlotEngine)
library(data.table)
dens <- data.table(
  x=c(0,1,2,3,4,5,6,7,8,9,10,11,12),
  y=c(0.04,0.08,0.16,0.28,0.42,0.55,0.62,0.58,0.44,0.28,0.16,0.08,0.04)
)
print(dens)
chart <- Distribution(
  data = dens,
  x = "x",
  y = "y",
  kind = "density",
  theme = "editorial"
)

print(formals(Distribution))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Curve", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE)
)
