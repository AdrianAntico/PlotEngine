# Assumed discrete SIR on an explicit seven-node graph.
# NetworkIntelligence 0.3.0 returns the trajectory, centrality, components, and reach.
# The edge list is the input. Diffusion does not use edge weight as a probability.
library(PlotEngine)
library(NetworkIntelligence)
library(data.table)

network_nodes <- c("ada", "ben", "cio", "dax", "eve", "fox", "gia")
network_edges <- data.table(
  from = c("ada", "ben", "ada", "ben", "eve"),
  to = c("ben", "cio", "cio", "dax", "fox"),
  weight = c(1, 1, 5, 1, 1)
)
network_graph <- ni_graph(network_edges, nodes = network_nodes, directed = FALSE)
if (is_ni_failure(network_graph)) stop(network_graph$message)

diffusion_certain <- ni_diffusion(network_graph, "ada", p_transmit = 1, steps = 3L, rng_seed = 1L)
diffusion_partial <- ni_diffusion(network_graph, "ada", p_transmit = 0.5, steps = 4L, rng_seed = 2L)
diffusion_ensemble <- ni_diffusion_ensemble(
  network_graph, "ada", p_transmit = 0.5, steps = 4L, rng_seeds = 1:6
)
if (any(vapply(list(diffusion_certain, diffusion_partial, diffusion_ensemble), is_ni_failure, logical(1)))) {
  stop("Network diffusion returned a failure.")
}
network_centrality <- ni_centrality(network_graph)
network_components <- ni_components(network_graph)

component_fill <- c("#1d4e89", "#0e8f7a", "#c4962c", "#c43b52")
component_of <- setNames(rep(NA_character_, length(network_nodes)), network_nodes)
component_color <- setNames(rep(NA_character_, length(network_nodes)), network_nodes)
for (i in seq_along(network_components$payload$components)) {
  members <- as.character(network_components$payload$components[[i]])
  component_of[members] <- paste0("component-", i)
  component_color[members] <- component_fill[[((i - 1L) %% length(component_fill)) + 1L]]
}
node_degree <- setNames(as.numeric(network_centrality$payload$degree), network_graph$nodes)
node_betweenness <- setNames(as.numeric(network_centrality$payload$betweenness), network_graph$nodes)
state_fill <- c(S = "#1d4e89", I = "#c43b52", R = "#0e8f7a")

scene_edges <- data.table(
  id = paste0("edge-", seq_len(nrow(network_edges))),
  source = network_edges$from,
  target = network_edges$to
)

structure_nodes <- data.table(
  id = network_graph$nodes,
  label = paste0(network_graph$nodes, " deg ", node_degree[network_graph$nodes]),
  fill = unname(component_color[network_graph$nodes]),
  height = 9,
  group = unname(component_of[network_graph$nodes])
)
network_structure <- Scene(
  structure_nodes, relationships = scene_edges, layout = "layered",
  TitleParams = TitleParams(text = paste0(
    network_components$payload$n_components,
    " components. Giant: ",
    paste(network_components$payload$giant, collapse = ", ")
  ))
)

trajectory <- rbindlist(list(
  data.table(diffusion_certain$payload$trajectory, scenario = "certain"),
  data.table(diffusion_partial$payload$trajectory, scenario = "partial")
))
setnames(trajectory, "t", "time")
trajectory[, time := as.integer(time)]
trajectory[, node := as.character(node)]
trajectory[, state := as.character(state)]
start_rows <- trajectory[scenario == "certain" & time == 0L]
network_state <- Scene(
  data.table(id = start_rows$node, label = paste0(start_rows$node, " · ", start_rows$state)),
  relationships = scene_edges, layout = "layered",
  TitleParams = TitleParams(text = "certain · t = 0 · associative SIR, weight ignored")
)

counts <- trajectory[, .N, by = .(scenario, time, state)]
counts[, series := paste(scenario, state)]
network_counts <- Lines(
  counts, x = "time", y = "N", group = "series",
  TitleParams = TitleParams(text = "Node counts by returned state")
)

reach <- data.table(
  node = names(diffusion_ensemble$payload$reach_frequency),
  reach_frequency = round(unname(diffusion_ensemble$payload$reach_frequency), 4)
)
network_reach <- Bars(
  reach, x = "node", y = "reach_frequency",
  TitleParams = TitleParams(text = "Ensemble reach under the assumed process")
)
network_between <- data.table(node = names(node_betweenness), betweenness = unname(node_betweenness))
network_betweenness <- Bars(
  network_between, x = "node", y = "betweenness",
  TitleParams = TitleParams(text = "Returned betweenness")
)

network_board <- Display(
  list(
    state = network_state, structure = network_structure, counts = network_counts,
    reach = network_reach, betweenness = network_betweenness
  ),
  columns = 2L
)

if (sys.nframe() == 0L) {
  print(network_board)
}
