library(PlotEngine)
library(data.table)

data <- data.table(
  scenario = c("base", "base", "base", "base", "base", "base", "base", "base", "base", "alternative", "alternative", "alternative", "alternative", "alternative", "alternative", "alternative", "alternative", "alternative"),
  state = c(0, 0, 0, 1, 1, 1, 2, 2, 2, 0, 0, 0, 1, 1, 1, 2, 2, 2),
  id = c("A", "B", "C", "A", "B", "C", "A", "B", "C", "A", "B", "C", "A", "B", "C", "A", "B", "C"),
  value = c(5.0, 8.0, 6.0, 7.0, 9.0, 5.0, 9.0, 10.0, 7.0, 4.0, 7.0, 5.0, 6.0, 8.0, 7.0, 7.0, 9.0, 8.0),
  comparison = c(4.0, 7.0, 7.0, 6.0, 8.0, 6.0, 8.0, 9.0, 8.0, 5.0, 6.0, 6.0, 7.0, 7.0, 8.0, 8.0, 8.0, 9.0),
  heading = c("Supplied position 0", "Supplied position 0", "Supplied position 0", "Supplied position 1", "Supplied position 1", "Supplied position 1", "Supplied position 2", "Supplied position 2", "Supplied position 2", "Supplied position 0", "Supplied position 0", "Supplied position 0", "Supplied position 1", "Supplied position 1", "Supplied position 1", "Supplied position 2", "Supplied position 2", "Supplied position 2"),
  explanation = c("Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.")
)
print(data)
first <- data[scenario == "base" & state == 0]
line <- Lines(
  first,
  x="id",
  y="value",
  keys="id",
  selection_group="atlas",
  ToolboxStyle=ToolboxStyle(show=FALSE)
)
bars <- Bars(
  first,
  x="id",
  y="comparison",
  keys="id",
  selection_group="atlas",
  ToolboxStyle=ToolboxStyle(show=FALSE)
)
chart <- World(
  data,
  views=list(line,bars),
  time="state",
  keys="id",
  scenario="scenario",
  selection_group="atlas",
  guide=list(heading="heading",text="explanation"),
  height=640
)
