vi_controls_for_widget <- function(controls) {
  controls <- vi_as_controls(controls)
  # The widget script reads registerTheme; the R field is register_theme.
  list(
    renderer = controls[["renderer"]],
    theme = controls[["theme"]],
    on = controls[["on"]],
    registerTheme = controls[["register_theme"]],
    init = controls[["init"]],
    group = controls[["group"]]
  )
}

vi_as_chart <- function(chart) {
  vi_reject_foreign(chart)
  if (inherits(chart, "vi_payload") || inherits(chart, "vi_controls")) {
    stop("`chart` must be a vi_chart() or a native ECharts option list.", call. = FALSE)
  }
  if (inherits(chart, "vi_chart") ||
      identical(chart[["contract"]], "visualizationintelligence.chart")) {
    option <- vi_as_option(chart[["option"]])
    controls <- vi_as_controls(chart[["controls"]])
    return(list(option = option, controls = controls))
  }
  if (is.list(chart)) {
    return(list(option = vi_as_option(chart), controls = vi_controls()))
  }
  stop("`chart` must be a vi_chart() or a native ECharts option list.", call. = FALSE)
}

#' Render a chart specification or a bare ECharts option list.
#'
#' A payload dataset is attached only when \code{option$dataset} is \code{NULL}.
#' When both are set, this function stops and leaves the caller's lists
#' unchanged. Event handlers stay on \code{x$controls} and are not written
#' into the option.
#'
#' @param chart A \code{vi_chart()} value or a named ECharts option list.
#' @param payload A \code{vi_payload()} value, or \code{NULL}.
#' @param width Widget width passed to htmlwidgets.
#' @param height Widget height passed to htmlwidgets.
#' @param elementId Optional DOM id.
#' @return An htmlwidget of type \code{visualizationintelligence}.
#'   \code{widget$x$option} is the ECharts option. \code{widget$x$controls}
#'   holds renderer, theme, handlers, and group.
#' @importFrom htmlwidgets JS createWidget shinyRenderWidget shinyWidgetOutput sizingPolicy
#' @export
vi_render <- function(chart, payload = NULL, width = NULL, height = NULL, elementId = NULL) {
  spec <- vi_as_chart(chart)
  option <- spec[["option"]]
  if (!is.null(payload)) {
    option <- vi_attach_payload(option, payload)
  }
  htmlwidgets::createWidget(
    name = "visualizationintelligence",
    x = list(
      option = option,
      controls = vi_controls_for_widget(spec[["controls"]])
    ),
    width = width,
    height = height,
    package = "VisualizationIntelligence",
    elementId = elementId,
    sizingPolicy = htmlwidgets::sizingPolicy(
      defaultWidth = "100%",
      defaultHeight = 400,
      padding = 0,
      viewer.padding = 0,
      browser.fill = TRUE,
      viewer.fill = TRUE
    )
  )
}
