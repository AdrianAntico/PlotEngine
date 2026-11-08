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
  SeriesParams = SeriesParams(shading = "realistic"),
  theme = "nocturne",
  TitleParams = TitleParams(
    text = "Explore a supplied surface"
  ),
  Grid3DParams = Grid3DParams(
    ViewControlParams = ViewControlParams(
      alpha = 30,
      beta = 35,
      distance = 180,
      autoRotate = FALSE
    )
  ),
  RealisticMaterialParams = RealisticMaterialParams(
    roughness = 0.45,
    metalness = 0.15
  )
)
chart
