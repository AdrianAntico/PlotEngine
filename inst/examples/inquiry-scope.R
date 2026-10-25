# Inquiry architecture from ScopingIntelligence 0.2.1 gold graphs.
# Layered positions are the scene layout of the returned edges.
# Status, relations, feasibility, cost rank, and the scope terminal are package outputs.
library(VisualizationIntelligence)
library(ScopingIntelligence)
library(data.table)

inquiries <- list(
  simpler = scp_gold_simpler_path,
  infeasible = scp_gold_infeasible_alternative,
  missing = scp_gold_missing_knowledge
)
scope_labels <- c(
  "Simpler path",
  "Infeasible original",
  "Missing knowledge"
)

scope_fill <- function(status) {
  switch(as.character(status)[1],
    established = "#0e8f7a",
    refuted = "#c43b52",
    unresolved = "#e07a2f",
    declared = "#1d4e89",
    proposed = "#8a5a12",
    alternative = "#3c7ea6",
    "#4a3d8f"
  )
}
scope_edge_color <- function(relation) {
  switch(as.character(relation)[1],
    NECESSARY_FOR = "#1d4e89",
    REALIZES = "#0e8f7a",
    REPAIRS = "#c4962c",
    "#5b6d82"
  )
}
scope_short <- function(id) {
  id <- as.character(id)[1]
  if (startsWith(id, "goal:")) "Goal"
  else if (identical(id, "state")) "State"
  else if (startsWith(id, "repair:")) sub("^repair:", "", id)
  else id
}
scope_relation <- function(relation) {
  switch(as.character(relation)[1],
    NECESSARY_FOR = "needs",
    REALIZES = "realizes",
    REPAIRS = "repairs",
    relation
  )
}
scope_mark <- function(status) {
  switch(as.character(status)[1],
    established = "set",
    unresolved = "open",
    declared = "named",
    proposed = "proposed",
    alternative = "alt",
    refuted = "refuted",
    outcome = "out",
    condition = "cond",
    status
  )
}
scope_field <- function(artifact, field) {
  if (!is.null(artifact[[field]])) artifact[[field]] else artifact$payload[[field]]
}

scope_scenes <- list()
scope_outcomes <- list()
scope_paths <- list()
scope_terminals <- list()
for (name in names(inquiries)) {
  graph <- inquiries[[name]]()
  nodes <- scp_graph_nodes(graph)
  edges <- scp_graph_edges(graph)
  scoped <- scp_scope(graph)
  node_rows <- rbindlist(lapply(nodes, function(node) {
    status <- node$status
    if (is.null(status) || length(status) != 1L || is.na(status) || !nzchar(status)) {
      status <- node$node_type
    }
    data.table(
      id = node$node_id,
      label = paste0(scope_short(node$node_id), " · ", scope_mark(status)),
      fill = scope_fill(status),
      group = node$node_type
    )
  }))
  edge_rows <- rbindlist(lapply(edges, function(edge) {
    data.table(
      id = edge$edge_id,
      source = edge$source_id,
      target = edge$target_id,
      label = scope_relation(edge$relation),
      relation = edge$relation,
      color = scope_edge_color(edge$relation)
    )
  }))
  terminal <- scope_field(scoped, "terminal_case")
  best <- scope_field(scoped, "best_feasible_path")
  best_text <- if (is.null(best)) {
    "no feasible path"
  } else {
    paste(best$path_id, best$cost, best$kind)
  }
  reason <- scope_field(scoped, "replacement_reason")
  title <- paste0(terminal, " · ", best_text)
  scope_scenes[[name]] <- list(nodes = node_rows, edges = edge_rows, title = title, reason = reason)
  scope_terminals[[name]] <- terminal
  evaluated <- scope_field(scoped, "evaluated")
  scope_outcomes[[name]] <- rbindlist(lapply(evaluated, function(item) {
    data.table(
      inquiry = name,
      outcome = item$outcome_id,
      feasible = as.integer(isTRUE(item$feasible)),
      blockers = as.integer(item$n_blockers)
    )
  }))
  if (length(graph$paths)) {
    scope_paths[[name]] <- rbindlist(lapply(graph$paths, function(path) {
      data.table(
        inquiry = name,
        path = path$path_id,
        cost_rank = as.integer(path$cost_rank),
        kind = path$kind
      )
    }))
  }
}

scope_registry <- data.table(inquiry = names(inquiries), marker = "scope")
scope_frames <- vi_prepare_frames(scope_registry, "inquiry", "marker")
scope_scene <- vi_evolution(
  function(frame) {
    key <- as.character(frame$data$inquiry[[1]])
    spec <- scope_scenes[[key]]
    drawn <- lapply(seq_len(nrow(spec$edges)), function(i) {
      row <- as.list(spec$edges[i])
      if (!identical(as.character(row$relation), "REALIZES")) row$label <- NULL
      row
    })
    vi_scene(
      spec$nodes, drawn,
      annotations = list(
        list(id = "key-needs", text = "navy needs", x = 0, y = -78, color = "#1d4e89"),
        list(id = "key-repairs", text = "gold repairs", x = 42, y = -78, color = "#c4962c"),
        list(id = "key-realizes", text = "teal realizes", x = 86, y = -78, color = "#0e8f7a")
      ),
      style = list(route = "orthogonal", background = "#f5f7fb", label_color = "#f8fafc"),
      title = spec$title, layout = "layered", transition = TRUE
    )
  },
  scope_frames, labels = scope_labels, interval = 900, loop = FALSE, autoplay = FALSE,
  show_controls = TRUE, playback_group = "inquiry-scope", elementId = "scope-scene",
  frame_order = "supplied"
)

scope_outcome_dt <- rbindlist(scope_outcomes)
scope_feasible <- vi_bar(
  scope_outcome_dt, "outcome", "feasible", group = "inquiry",
  title = "Returned outcome feasibility",
  x_label = "Outcome", y_label = "Feasible (1) or blocked (0)",
  y_min = 0, y_max = 1, legend = "bottom",
  native = list(animation = FALSE)
)
scope_path_dt <- rbindlist(scope_paths)
scope_costs <- vi_bar(
  scope_path_dt, "path", "cost_rank", group = "inquiry",
  title = "Returned path cost rank",
  x_label = "Path", y_label = "Cost rank",
  y_min = 0, legend = "bottom",
  native = list(animation = FALSE)
)

scope_board <- vi_board(list(
  vi_panel(scope_scene, row = 1L, col = 1L, colspan = 2L, height = "720px"),
  vi_panel(scope_feasible, row = 2L, col = 1L, height = "420px"),
  vi_panel(scope_costs, row = 2L, col = 2L, height = "420px")
), columns = 2L)

if (sys.nframe() == 0L) {
  print(vi_board_html(scope_board))
}
