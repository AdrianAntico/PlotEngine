library(PlotEngine)

library(data.table)

data <- data.table(scenario = c("base", "base", "base", "base", "base", "base", "base", "base", "base",
    "alternative", "alternative", "alternative", "alternative", "alternative", "alternative", "alternative",
    "alternative", "alternative"), state = c(0, 0, 0, 1, 1, 1, 2, 2, 2, 0, 0, 0, 1, 1, 1, 2, 2, 2), id = c("A",
    "B", "C", "A", "B", "C", "A", "B", "C", "A", "B", "C", "A", "B", "C", "A", "B", "C"), value = c(5,
    8, 6, 7, 9, 5, 9, 10, 7, 4, 7, 5, 6, 8, 7, 7, 9, 8), comparison = c(4, 7, 7, 6, 8, 6, 8, 9, 8, 5,
    6, 6, 7, 7, 8, 8, 8, 9), heading = c("Supplied position 0", "Supplied position 0", "Supplied position 0",
    "Supplied position 1", "Supplied position 1", "Supplied position 1", "Supplied position 2", "Supplied position 2",
    "Supplied position 2", "Supplied position 0", "Supplied position 0", "Supplied position 0", "Supplied position 1",
    "Supplied position 1", "Supplied position 1", "Supplied position 2", "Supplied position 2", "Supplied position 2"),
    explanation = c("Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.",
        "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.",
        "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.",
        "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.",
        "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.",
        "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.",
        "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.",
        "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time.",
        "Illustrative supplied observations; position is not calendar time.", "Illustrative supplied observations; position is not calendar time."))

print(data)

first <- data[scenario == "base" & state == 0]

line <- Lines(first, x = "id", y = "value", keys = "id", selection_group = "atlas", ToolboxParams = ToolboxParams(show = FALSE))

bars <- Bars(first, x = "id", y = "comparison", keys = "id", selection_group = "atlas", ToolboxParams = ToolboxParams(show = FALSE))

chart <- World(data, views = list(line, bars), time = "state", keys = "id", scenario = "scenario", selection_group = "atlas",
    GuideParams = GuideParams(heading = "heading", text = "explanation"), height = 640)
