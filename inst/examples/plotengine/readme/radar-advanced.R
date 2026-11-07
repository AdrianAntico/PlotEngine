library(PlotEngine)

library(data.table)

radar <- data.table(
  profile = c("Harbor", "Market"),
  clarity = c(8, 6),
  coverage = c(7, 9),
  stability = c(6, 7),
  speed = c(9, 5)
)

print(radar)

chart <- Radar(
  data = radar,
  variables = c("clarity", "coverage", "stability", "speed"),
  bounds = list(
    clarity = c(0, 10),
    coverage = c(0, 10),
    stability = c(0, 10),
    speed = c(0, 10)
  ),
  label = "profile",
  TitleParams = TitleParams(
    text = "Profiles"
  ),
  RadarParams = RadarParams(
    radius = "68%",
    center = c("50%", "45%")
  )
)
