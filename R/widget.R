# Keep public option rows unchanged. Only the widget wire packs long plain
# numeric coordinate pairs into an ordinary matrix: jsonlite writes the same
# nested JSON arrays in one vectorized pass. Named items, selection keys,
# callbacks, dates and other classes retain their existing serialization.
.vi_compact_coordinate_rows <- function(option) {
  for(i in seq_along(option$series)) {
    rows<-option$series[[i]]$data
    if(!is.list(rows)||length(rows)<256L||!is.null(names(rows)))next
    plain<-vapply(rows,function(row) {
      if(!is.list(row)||length(row)!=2L||!is.null(names(row)))return(FALSE)
      a<-row[[1L]];b<-row[[2L]]
      length(a)==1L&&length(b)==1L&&typeof(a)%in%c("integer","double")&&typeof(b)%in%c("integer","double")&&is.null(attributes(a))&&is.null(attributes(b))
    },logical(1))
    if(all(plain))option$series[[i]]$data<-base::matrix(unlist(rows,use.names=FALSE),ncol=2L,byrow=TRUE)
  }
  option
}

# 17 significant digits is the jsonlite maximum that round-trips binary64.
# The default 16-digit spelling of double.xmax parses as Infinity.
# POSIXct uses six fractional digits; instants below one microsecond can move.
vi_json_args <- function() {
  list(
    digits = 17L,
    use_signif = TRUE,
    time_format = "%Y-%m-%dT%H:%M:%OS6Z"
  )
}

vi_reject_nonfinite <- function(x) {
  if (is.null(x) || inherits(x, "JS_EVAL") || is.function(x)) {
    return(invisible(NULL))
  }
  if (is.atomic(x)) {
    # is.numeric() is false for Date, POSIXct, difftime, and complex.
    if (any(is.infinite(x) | is.nan(x))) {
      stop(
        "Inf, -Inf, and NaN cannot be JSON numbers. vi_render() leaves the caller data unchanged. NA is transmitted as null.",
        call. = FALSE
      )
    }
    return(invisible(NULL))
  }
  if (is.list(x)) {
    for (child in x) {
      vi_reject_nonfinite(child)
    }
  }
  invisible(NULL)
}

vi_controls_for_widget <- function(controls) {
  controls <- vi_as_controls(controls)
  connect <- controls[["connect"]]
  update <- controls[["update"]]
  # The widget script reads registerTheme and registerSeries.
  # The R fields are register_theme and register_series.
  list(
    renderer = controls[["renderer"]],
    theme = controls[["theme"]],
    on = controls[["on"]],
    registerTheme = controls[["register_theme"]],
    init = controls[["init"]],
    group = controls[["group"]],
    connect = isTRUE(connect),
    update = if (identical(update, "merge") || identical(update, "reset")) update else "replace",
    replaceMerge = controls[["replace_merge"]],
    registerSeries = controls[["register_series"]],
    registerMaps = controls[["register_maps"]]
  )
}

vi_as_chart <- function(chart) {
  vi_reject_foreign(chart)
  if (inherits(chart, "vi_payload") || inherits(chart, "vi_controls")) {
    stop("`chart` must be a vi_chart() or a native ECharts option list.", call. = FALSE)
  }
  if (inherits(chart, "vi_chart") ||
      identical(chart[["contract"]], "plotengine.chart")) {
    option <- vi_as_option(chart[["option"]])
    controls <- vi_as_controls(chart[["controls"]])
    return(list(option = option, controls = controls))
  }
  if (is.list(chart)) {
    return(list(option = vi_as_option(chart), controls = vi_controls()))
  }
  stop("`chart` must be a vi_chart() or a native ECharts option list.", call. = FALSE)
}

.vi_wire_size <- function(data, display) {
  if(!is.null(display$width))data$size$width<-display$width
  for(key in display$fixed_size)data$size[key]<-list(display[[key]])
  data
}

.vi_render_wire <- function(chart,payload=NULL) {
  spec <- vi_as_chart(chart)
  option <- .vi_compact_coordinate_rows(spec[["option"]])
  if (!is.null(payload)) {
    option <- vi_attach_payload(option, payload)
  }
  controls <- vi_controls_for_widget(spec[["controls"]])
  .vi_widget_wire(option, controls)
}

#' Render a chart specification or a bare ECharts option list.
#'
#' A payload dataset is attached only when \code{option$dataset} is \code{NULL}.
#' When both are set, this function stops and leaves the caller's lists
#' unchanged. Event handlers stay on \code{x$controls} and are not written
#' into the option. Finite doubles on the HTML and Shiny payload are
#' serialized with 17 significant digits so the JSON number round-trips
#' through JavaScript. htmlwidgets reads those arguments from
#' \code{createPayload(widget)}. A direct \code{toJSON(widget$x)} call keeps
#' the 16-digit default. \code{Inf}, \code{-Inf}, and \code{NaN} stop the
#' render. \code{NA} is transmitted as JSON null.
#'
#' @param chart A retained \code{vi_visualization}, a \code{vi_chart()} value or a named ECharts option list.
#' @param payload A \code{vi_payload()} value, or \code{NULL}.
#' @param width Widget width passed to htmlwidgets.
#' @param height Widget height passed to htmlwidgets.
#' @param elementId Optional DOM id.
#' @return An htmlwidget of type \code{plotengine}.
#'   \code{widget$x$option} is the ECharts option. \code{widget$x$controls}
#'   holds renderer, theme, handlers, group, connect, update, replaceMerge,
#'   and registerSeries.
#' @importFrom htmlwidgets JS createWidget shinyRenderWidget shinyWidgetOutput sizingPolicy
vi_render <- function(chart, payload = NULL, width = NULL, height = NULL, elementId = NULL) {
  if(is.null(width)&&!is.null(chart$display$width))width<-chart$display$width
  if(is.null(height)&&!is.null(chart$display$height))height<-chart$display$height
  if(inherits(chart,"vi_visualization")) {
    if(!is.null(payload))stop("VI_RENDER: a retained chart already owns its supplied data; omit payload",call.=FALSE)
    return(vi_widget(chart,width=width,height=height,elementId=elementId))
  }
  wire <- .vi_render_wire(chart,payload)
  data <- wire$data
  callbacks <- wire$callbacks
  # htmlwidgets 1.6.4 reads TOJSON_ARGS only from a child named x.
  # createPayload(widget) is that object. Do not replace htmlwidgets:::toJSON.
  attr(data, "TOJSON_ARGS") <- vi_json_args()

  attr(data, "vi_presentation_native") <- chart$presentation_native
  data <- .vi_wire_size(data, chart$display)
  widget <- htmlwidgets::createWidget(
    name = "plotengine",
    preRenderHook = .vi_widget_pre_render,
    x = data,
    width = width,
    height = height,
    package = "PlotEngine",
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
  widget<-vi_live(widget,chart$metadata)
  # Same sparse, byte-exact inventory as retained widgets. Publication strips
  # private callback attributes; subsequent edits may restore only admitted code.
  attr(widget,"vi_message_callbacks") <- callbacks
  widget
}
