# Assumed discrete SIR on an explicit seven-node graph.
# NetworkIntelligence 0.3.0 returns the trajectory, centrality, components, and reach.
# The edge list is the input. Diffusion does not use edge weight as a probability.
library(VisualizationIntelligence)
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
network_structure <- vi_scene(
  structure_nodes, scene_edges,
  style = list(route = "orthogonal", background = "#f5f7fb", label_color = "#f8fafc"),
  title = paste0(
    network_components$payload$n_components,
    " components. Giant: ",
    paste(network_components$payload$giant, collapse = ", ")
  ),
  layout = "layered", transition = FALSE
)

trajectory <- rbindlist(list(
  data.table(diffusion_certain$payload$trajectory, scenario = "certain"),
  data.table(diffusion_partial$payload$trajectory, scenario = "partial")
))
setnames(trajectory, "t", "time")
trajectory[, time := as.integer(time)]
trajectory[, node := as.character(node)]
trajectory[, state := as.character(state)]
network_frames <- vi_prepare_frames(trajectory, "time", "node", scenario = "scenario")
network_state <- vi_evolution(
  function(frame) {
    rows <- as.data.table(frame$data)
    nodes <- data.table(
      id = rows$node,
      label = paste0(rows$node, " · ", rows$state),
      fill = unname(state_fill[rows$state]),
      height = 9,
      group = unname(component_of[rows$node])
    )
    vi_scene(
      nodes, scene_edges,
      style = list(route = "orthogonal", background = "#f5f7fb", label_color = "#f8fafc"),
      title = paste0(
        rows$scenario[[1]], " · t = ", rows$time[[1]],
        " · associative SIR, weight ignored"
      ),
      layout = "layered", transition = TRUE
    )
  },
  network_frames,
  labels = paste0(network_frames$frame_keys$scenario, ", t = ", network_frames$frame_keys$time),
  interval = 900, loop = FALSE, autoplay = FALSE, show_controls = TRUE,
  playback_group = "network-diffusion", elementId = "network-state"
)

counts <- trajectory[, .N, by = .(scenario, time, state)]
counts[, series := paste(scenario, state)]
network_counts <- vi_line(
  counts, "time", "N", group = "series",
  title = "Node counts by returned state",
  x_label = "Step", y_label = "Nodes",
  x_min = 0, y_min = 0, y_max = 7, legend = "bottom",
  native = list(animation = FALSE)
)

reach <- data.table(
  node = names(diffusion_ensemble$payload$reach_frequency),
  reach_frequency = round(unname(diffusion_ensemble$payload$reach_frequency), 4)
)
network_reach <- vi_bar(
  reach, "node", "reach_frequency",
  title = "Ensemble reach under the assumed process",
  x_label = "Node", y_label = "Share of seeds reached",
  y_min = 0, y_max = 1,
  native = list(animation = FALSE)
)
network_between <- data.table(node = names(node_betweenness), betweenness = unname(node_betweenness))
network_betweenness <- vi_bar(
  network_between, "node", "betweenness",
  title = "Returned betweenness",
  x_label = "Node", y_label = "Betweenness",
  y_min = 0, legend = "bottom",
  native = list(animation = FALSE)
)

network_board <- vi_board(list(
  vi_panel(network_state, row = 1L, col = 1L, height = "640px"),
  vi_panel(network_structure, row = 1L, col = 2L, height = "640px"),
  vi_panel(network_counts, row = 2L, col = 1L, height = "420px"),
  vi_panel(network_reach, row = 2L, col = 2L, height = "420px"),
  vi_panel(network_betweenness, row = 3L, col = 1L, colspan = 2L, height = "380px")
), columns = 2L)

if (sys.nframe() == 0L) {
  print(vi_board_html(network_board))
}
