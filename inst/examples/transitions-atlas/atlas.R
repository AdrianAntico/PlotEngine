# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public VI. The tables are illustrative state and process fixtures.
# Identities, directions, and weights are the supplied columns.
library(PlotEngine)
args <- commandArgs(trailingOnly = TRUE)
out <- args[[1]]
here <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

read_table <- function(file, character_cols, numeric_cols = character()) {
  classes <- list(character = character_cols)
  if (length(numeric_cols)) classes$numeric <- numeric_cols
  data.table::fread(file.path(here, file), colClasses = classes)
}
panel <- function(board, index) board$panels[[index]]$widget$x$option
cell_value <- function(opt, name) {
  cells <- opt$series[[1]]$data
  hit <- cells[[which(vapply(cells, function(z) identical(z$name, name), logical(1)))]]
  hit$value[[3]]
}
link_values <- function(opt) vapply(opt$series[[1]]$links, function(z) z$value, numeric(1))
scene_series <- function(chart, id) {
  chart$option$series[[which(vapply(chart$option$series, function(s) identical(s$id, id), logical(1)))]]
}
save_open <- function(chart, name) {
  path <- file.path(out, paste0(name, ".rds"))
  vi_save(chart, path)
  opened <- vi_open(path)
  vi_save(opened, file.path(out, paste0(name, ".html")))
  opened
}

states <- read_table("states.csv", c("id", "label"))
transitions <- read_table("transitions.csv", c("from", "to"), "value")
long_states <- read_table("long-states.csv", c("id", "label"), c("x", "y"))
long_transitions <- read_table("long-transitions.csv", c("from", "to"), "value")
many_states <- read_table("many-states.csv", c("id", "label"))
many_transitions <- read_table("many-transitions.csv", c("from", "to"), "value")
holding <- read_table("holding.csv", "state", c("duration", "value"))
populations <- read_table("populations.csv", "state", c("time", "value"))
scene_nodes <- read_table("scene-nodes.csv", c("id", "label", "group"))
scene_groups <- read_table("scene-groups.csv", c("id", "label"), "pad")
scene_edges <- read_table("scene-edges.csv", c("id", "source", "target", "label", "route"))

studio <- Transitions(states, transitions, focus = "intake", design = "studio", columns = 1, height = 560)
long <- Transitions(long_states, long_transitions, focus = "field", design = "copper", columns = 1, height = 560)
many <- Transitions(many_states, many_transitions, focus = "intake", design = "ink", columns = 1, height = 560)
curves <- Transitions(states, transitions, holding, populations, design = "editorial", columns = 1, height = 560)
layered <- Scene(scene_nodes, scene_edges, groups = scene_groups, layout = "layered", route = "orthogonal", design = "aurora", height = 560, TitleParams = TitleParams(text = "Supplied process"))
marked_edges <- scene_edges
marked_edges$color <- NA_character_
marked_edges$color[marked_edges$id == "returns"] <- "#aa3377"
marked <- Scene(scene_nodes, marked_edges, groups = scene_groups, layout = "layered", route = "orthogonal", design = "nocturne", height = 560, TitleParams = TitleParams(text = "Supplied marked route"))

boards <- list("states-studio" = studio, "states-long" = long, "states-many" = many, "states-curves" = curves)
opened <- lapply(names(boards), function(name) save_open(boards[[name]], name))
names(opened) <- names(boards)
save_open(layered, "scene-layered")
save_open(marked, "scene-marked")

net <- panel(opened[["states-studio"]], 2)
mat <- panel(opened[["states-studio"]], 1)
stopifnot(identical(opened[["states-studio"]]$panels[[1]]$height, "560px"))
stopifnot(identical(cell_value(mat, "Intake -> Review"), 6))
stopifnot(identical(cell_value(mat, "Review -> Hold"), 0))
stopifnot(identical(cell_value(mat, "Intake -> Intake"), 2))
stopifnot(identical(length(mat$series[[1]]$data), 5L))
stopifnot(identical(mat$grid$left, 95))
stopifnot(identical(link_values(net), c(6, 0, 4, 1)))
stopifnot(all(vapply(net$series[[1]]$links, function(z) z$source != z$target, logical(1))))
stopifnot(identical(net$series[[1]]$links[[2]]$name, "Review -> Hold"))
stopifnot(identical(net$series[[1]]$links[[1]]$lineStyle$curveness, 0.42))
stopifnot(identical(net$series[[1]]$links[[4]]$lineStyle$curveness, -0.42))
stopifnot(identical(net$series[[1]]$data[[1]]$symbolSize, 40))
stopifnot(identical(net$series[[1]]$data[[2]]$symbolSize, 26))
stopifnot(identical(net$series[[1]]$selectedMode, "single"))
stopifnot(identical(net$series[[1]]$edgeLabel$formatter, "{c}"))
stopifnot(identical(net$series[[1]]$edgeLabel$backgroundColor, net$backgroundColor))
stopifnot(!grepl("probability|conserv|causal|centrality", paste(net$title$subtext, mat$title$subtext), ignore.case = TRUE))

long_mat <- panel(opened[["states-long"]], 1)
long_net <- panel(opened[["states-long"]], 2)
stopifnot(identical(long_mat$grid$left, 168))
stopifnot(identical(long_mat$yAxis$axisLabel$overflow, "break"))
stopifnot(identical(link_values(long_net), c(6, 0, 3)))
stopifnot(identical(long_net$series[[1]]$links[[2]]$value, 0))

many_net <- panel(opened[["states-many"]], 2)
stopifnot(identical(length(many_net$series[[1]]$data), 6L))
stopifnot(identical(link_values(many_net), c(8, 5, 3, 2, 0, 4)))
stopifnot(identical(many_net$series[[1]]$data[[1]]$symbolSize, 40))

hold <- panel(opened[["states-curves"]], 3)
pop <- panel(opened[["states-curves"]], 4)
review <- hold$series[[which(vapply(hold$series, function(s) identical(s$name, "Review"), logical(1)))]]
review_values <- vapply(review$data, function(point) point[[2]], numeric(1))
stopifnot(anyNA(review_values))
stopifnot(isFALSE(review$connectNulls))
intake_pop <- pop$series[[which(vapply(pop$series, function(s) identical(s$name, "Intake"), logical(1)))]]
stopifnot(identical(vapply(intake_pop$data, function(point) point[[2]], numeric(1)), c(12, 9, 7)))

layered_open <- vi_open(file.path(out, "scene-layered.rds"))
marked_open <- vi_open(file.path(out, "scene-marked.rds"))
layered_edges <- scene_series(layered_open, "vi-scene-edges")
marked_edges_drawn <- scene_series(marked_open, "vi-scene-edges")
edge_label <- function(series, id) series$data[[which(vapply(series$data, function(z) identical(z$id, id), logical(1)))]]$viLabel
edge_color <- function(series, id) series$data[[which(vapply(series$data, function(z) identical(z$id, id), logical(1)))]]$itemStyle$color
stopifnot(identical(edge_label(layered_edges, "returns"), "returns"))
stopifnot(identical(edge_label(layered_edges, "files"), "files"))
stopifnot(!identical(tolower(edge_color(layered_edges, "returns")), "#5b6d82"))
stopifnot(identical(tolower(edge_color(marked_edges_drawn, "returns")), "#aa3377"))
stopifnot(!identical(tolower(edge_color(marked_edges_drawn, "files")), "#aa3377"))
stopifnot(identical(vapply(scene_series(layered_open, "vi-scene-nodes")$data, function(z) z$viLabel, ""), c("Request", "Screen", "Revise", "Approve", "Archive")))
stopifnot(identical(vapply(scene_series(layered_open, "vi-scene-groups")$data, function(z) z$viLabel, ""), c("Intake", "Review")))
cat("Public R transitions and scene create/save/reopen/export; supplied states and weights exact\n")
