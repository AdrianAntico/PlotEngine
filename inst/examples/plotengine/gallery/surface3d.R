library(PlotEngine)
library(data.table)

data <- data.table(
  x = c(0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0),
  y = c(0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0),
  z = c(-0.0, 1.0000000000000002, 2.0, 1.0, 1.0, 3.0, 4.0, 2.0, 2.0, 4.0, 6.0, 3.0, 1.0, 2.0, 3.0, 2.0)
)
print(data)

chart <- Surface3D(
  data,
  x = "x",
  y = "y",
  z = "z",
  shading = "realistic",
  theme = "nocturne",
  TitleStyle = TitleStyle(
    text = "Explore a supplied surface"
  ),
  Grid3DStyle = Grid3DStyle(
    viewControl = ViewControlStyle(
      alpha = 30,
      beta = 35,
      distance = 180,
      autoRotate = FALSE
    )
  ),
  RealisticMaterialStyle = RealisticMaterialStyle(
    roughness = 0.45,
    metalness = 0.15
  )
)
chart
