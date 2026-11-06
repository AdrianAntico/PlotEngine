library(PlotEngine)
library(data.table)
plane <- data.table(
  x=c(0,0,1,1),
  y=c(0,1,0,1),
  xend=c(1.4,0.8,2.2,1.6),
  yend=c(0.6,2,0.4,1.8)
)
print(plane)
chart <- Vectors(
  data = plane,
  x = "x",
  y = "y",
  xend = "xend",
  yend = "yend",
  theme = "studio"
)

print(formals(Vectors))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Vectors", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE)
)
