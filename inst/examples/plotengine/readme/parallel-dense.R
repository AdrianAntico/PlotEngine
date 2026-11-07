library(PlotEngine)

library(data.table)

par_dense <- data.table(
  id = c(
    "r01", "r02", "r03", "r04", "r05", "r06", "r07", "r08", "r09", "r10",
    "r11", "r12", "r13", "r14", "r15", "r16", "r17", "r18", "r19", "r20",
    "r21", "r22", "r23", "r24"
  ),
  density = c(
    14, 18, 22, 28, 16, 24, 31, 19, 26, 21, 35, 17, 15, 20, 27, 23, 18, 33,
    29, 16, 25, 22, 30, 19
  ),
  roast = c(
    11, 9, 13, 16, 10, 12, 15, 8, 14, 11, 17, 10, 12, 10, 14, 15, 9, 16,
    13, 8, 11, 12, 15, 10
  ),
  crema = c(
    4, 6, 3, 7, 5, 8, 2, 6, 4, 5, 9, 3, 5, 4, 7, 6, 3, 8, 5, 2, 6, 4, 7, 3
  ),
  acidity = c(
    6, 4, 7, 3, 5, 8, 2, 6, 4, 5, 3, 7, 5, 6, 3, 4, 8, 2, 6, 7, 4, 5, 3, 6
  ),
  soluble = c(
    19, 21, 18, 22, 20, 23, 17, 21, 19, 24, 16, 22, 20, 18, 23, 21, 19, 22,
    0.004, 24, 18, 21, 14000, 20
  ),
  cohort = c(rep("Weekday", 12), rep("Weekend", 12))
)

print(par_dense)

labeled <- setnames(
  copy(
    par_dense
  ),
  c("density", "roast", "crema", "acidity", "soluble"),
  c(
    "Bean density", "Roast minutes", "Crema depth", "Cup acidity",
    "Soluble yield percent"
  )
)

chart <- Parallel(
  labeled,
  variables = c(
    "Bean density", "Roast minutes", "Crema depth", "Cup acidity",
    "Soluble yield percent"
  ),
  id = "id",
  group = "cohort",
  TitleParams = TitleParams(
    text = "Cup profiles"
  )
)
