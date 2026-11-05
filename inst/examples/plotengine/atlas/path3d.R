library(PlotEngine)
library(data.table)
path_course <- data.table(
  x=c(0,1,2,3,0,1,2),
  y=c(0,1,1,0,2,2,3),
  z=c(0,2,1,0.5,1,2.5,1.5),
  path=c("east","east","east","east","west","west","west"),
  step=c(3,1,2,4,2,1,3)
)
print(path_course)
chart <- Path3D(
  data = path_course,
  x = "x",
  y = "y",
  z = "z",
  path = "path",
  order = "step",
  theme = "ink"
)

print(formals(Path3D))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Paths",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE),
  grid3D = grid3D(
    viewControl = viewControl(
      alpha = 32,
      beta = 35,
      distance = 260,
      autoRotate = FALSE
    )
  )
)
