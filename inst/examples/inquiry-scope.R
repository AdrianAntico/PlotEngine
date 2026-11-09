# Inquiry architecture from ScopingIntelligence 0.2.1 gold graphs.
# Layered positions are the scene layout of the returned edges.
# Status, relations, feasibility, cost rank, and the scope terminal are package outputs.
library(PlotEngine)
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

scope_outcome_dt <- rbindlist(scope_outcomes)
scope_path_dt <- rbindlist(scope_paths)
drawn <- scope_scenes[[1]]
scope_scene <- Scene(
  drawn$nodes, relationships = drawn$edges[, .(id, source, target)], layout = "layered",
  TitleParams = TitleParams(text = drawn$title)
)
scope_feasible <- Bars(
  scope_outcome_dt, x = "outcome", y = "feasible", group = "inquiry",
  TitleParams = TitleParams(text = "Returned outcome feasibility")
)
scope_costs <- Bars(
  scope_path_dt, x = "path", y = "cost_rank", group = "inquiry",
  TitleParams = TitleParams(text = "Returned path cost rank")
)
scope_board <- Display(
  list(scene = scope_scene, feasible = scope_feasible, costs = scope_costs),
  columns = 2L
)

if (sys.nframe() == 0L) {
  print(scope_board)
}
