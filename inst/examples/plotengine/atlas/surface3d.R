library(PlotEngine)
library(data.table)
surf <- data.table(
  x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3),
  y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3),
  z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0)
)
print(surf)
chart <- Surface3D(
  data = surf,
  x = "x",
  y = "y",
  z = "z",
  theme = "studio"
)

print(formals(Surface3D))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Brew temperature", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE),
  Grid3DParams = Grid3DParams(
    ViewControlParams = ViewControlParams(
      alpha = 32,
      beta = 35,
      distance = 260,
      autoRotate = FALSE
    )
  )
)
