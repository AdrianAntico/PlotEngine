library(PlotEngine)
library(data.table)
vecs <- data.table(
  x=c(0,0,0),
  y=c(0,0,0),
  z=c(0,0,0),
  xend=c(2,1,1.2),
  yend=c(1,2,0.4),
  zend=c(0.4,0.2,1.5)
)
print(vecs)
chart <- Vectors3D(
  data = vecs,
  x = "x",
  y = "y",
  z = "z",
  xend = "xend",
  yend = "yend",
  zend = "zend",
  theme = "editorial"
)

print(formals(Vectors3D))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Vectors", TextStyleParams = TextStyleParams(fontSize = 24)),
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
