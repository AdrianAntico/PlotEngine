#' Shiny output for a VisualizationIntelligence widget.
#'
#' These bindings use the htmlwidgets Shiny helpers. The package does not
#' import shiny. The host application supplies shiny.
#'
#' @param outputId Output id.
#' @param width,height CSS size of the output container.
#' @return An htmlwidgets Shiny output container.
#' @export
visualizationintelligenceOutput <- function(outputId, width = "100%", height = "400px") {
  htmlwidgets::shinyWidgetOutput(
    outputId,
    "visualizationintelligence",
    width,
    height,
    package = "VisualizationIntelligence"
  )
}

#' Shiny renderer for a VisualizationIntelligence widget.
#'
#' @param expr Expression that returns a \code{vi_render()} widget.
#' @param env Environment in which to evaluate \code{expr}.
#' @param quoted Whether \code{expr} is already a quoted expression.
#' @return A Shiny render function.
#' @export
renderVisualizationintelligence <- function(expr, env = parent.frame(), quoted = FALSE) {
  if (!quoted) {
    expr <- substitute(expr)
  }
  htmlwidgets::shinyRenderWidget(
    expr,
    visualizationintelligenceOutput,
    env,
    quoted = TRUE
  )
}
