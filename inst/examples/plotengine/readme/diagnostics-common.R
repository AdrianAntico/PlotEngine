library(PlotEngine)

library(data.table)

diag <- data.table(
  fitted = c(8, 14, 18, 22, 27, 31, 36, 40, 45, 49, 54, 58, 63, 68, 72, 78),
  residual = c(
    1.2,
    -0.8,
    2.1,
    -1.4,
    0.6,
    -2.2,
    1.8,
    -0.4,
    2.6,
    -1.1,
    0.3,
    -2.5,
    1.5,
    -0.7,
    2,
    -1.6
  )
)

print(diag)

chart <- Update(
  Diagnostics(
    data = diag,
    x = "fitted",
    y = "residual",
    kind = "residuals",
    TitleParams = TitleParams(
      text = "Residuals"
    )
  ),
  AxisParams = ComponentsParams(
    AxisParams(
      axis = "x",
      name = "Fitted"
    ),
    AxisParams(
      axis = "y",
      name = "Residual"
    )
  )
)
