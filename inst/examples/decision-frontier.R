# Feasible frontier from DecisionIntelligence 0.1.5 and the direct-spend fixture.
# Resource, outcome, and marginal are the returned states.
# A selected state is not permission to act.
library(VisualizationIntelligence)
library(DecisionIntelligence)
library(data.table)

frontier_fixture <- aq_opt_fixture_direct()
frontier_units <- lapply(frontier_fixture$units, function(unit) {
  aq_opt_unit(
    unit$meta$id,
    aq_opt_mapping_direct(unit$payload, "spend"),
    control_min = 0.5, control_max = 7.5
  )
})
frontier_spec <- aq_opt_spec(
  frontier_units,
  start_boundary = "high_resource",
  traversal = "remove_resource",
  step = list(kind = "control_delta", value = 0.5),
  resource_lower = 4, resource_upper = 18,
  coupling = "separable",
  node_id = "portfolio"
)
frontier_revision <- aq_opt_build_frontier(frontier_spec)
if (!isTRUE(frontier_revision$ok) || !nrow(frontier_revision$states)) {
  stop("DecisionIntelligence did not return frontier states.")
}
frontier_states <- data.table::copy(frontier_revision$states)
data.table::setorder(frontier_states, resource)
frontier_choices <- rbindlist(lapply(c(8, 12, 16), function(resource) {
  hit <- aq_opt_select(frontier_revision, resource)
  if (!isTRUE(hit$ok)) stop("DecisionIntelligence refused a frontier selection.")
  data.table(
    choice = paste0("requested ", resource),
    resource = hit$selected$resource,
    outcome = hit$selected$outcome,
    interpolated = isTRUE(hit$selected$interpolated),
    trusted = isTRUE(hit$selected$trusted)
  )
}))

frontier_curve <- vi_line(
  frontier_states, "resource", "outcome",
  title = "Returned frontier. A selected state is not permission to act.",
  x_label = "Resource", y_label = "Outcome",
  native = list(animation = FALSE)
)
frontier_marginal <- vi_line(
  frontier_states, "resource", "marginal",
  title = "Returned marginal outcome",
  x_label = "Resource", y_label = "Marginal",
  native = list(animation = FALSE)
)
frontier_selected <- vi_scatter(
  frontier_choices, "resource", "outcome", group = "choice", symbol_size = 16,
  title = "Selections at requested resources 8, 12, and 16",
  x_label = "Selected resource", y_label = "Selected outcome",
  legend = "bottom", native = list(animation = FALSE)
)

frontier_board <- vi_board(list(
  vi_panel(frontier_curve, row = 1L, col = 1L, height = "460px"),
  vi_panel(frontier_marginal, row = 1L, col = 2L, height = "460px"),
  vi_panel(frontier_selected, row = 2L, col = 1L, colspan = 2L, height = "420px")
), columns = 2L)

if (sys.nframe() == 0L) {
  print(vi_board_html(frontier_board))
}
