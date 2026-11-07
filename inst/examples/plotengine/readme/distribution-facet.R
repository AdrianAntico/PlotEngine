library(PlotEngine)

library(data.table)

dens_series <- data.table(
  x = c(
    0,
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    0,
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12
  ),
  y = c(
    0.04,
    0.08,
    0.16,
    0.28,
    0.42,
    0.55,
    0.62,
    0.58,
    0.44,
    0.28,
    0.16,
    0.08,
    0.04,
    0.08,
    0.18,
    0.32,
    0.48,
    0.58,
    0.52,
    0.36,
    0.22,
    0.12,
    0.08,
    0.06,
    0.04,
    0.03
  ),
  series = c(
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening"
  )
)

print(dens_series)

chart <- Distribution(
  data = dens_series,
  x = "x",
  y = "y",
  kind = "density",
  TitleParams = TitleParams(
    text = "Curve"
  ),
  group = "series",
  display = "grid"
)
