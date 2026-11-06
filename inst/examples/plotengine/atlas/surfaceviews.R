library(PlotEngine)
library(data.table)
surf <- data.table(
  x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3),
  y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3),
  z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0)
)
print(surf)
chart <- SurfaceViews(
  data = surf,
  x = "x",
  y = "y",
  z = "z",
  theme = "editorial"
)

print(formals(SurfaceViews))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE)
)
