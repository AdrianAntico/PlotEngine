# Serialize repeated presentation fields before htmlwidgets walks the widget
# looking for JS callbacks. The public widget remains an editable R list.
.vi_json_fragment <- local({
  previous <- new.env(parent = emptyenv())
  function(value, slot, args) {
    if (!is.list(value) || is.object(value) || !length(value)) return(value)
    key <- serialize(list(value, args), NULL, version = 2)
    if (length(key) > 65536L) return(value)
    prior <- previous[[slot]]
    if (!is.null(prior) && identical(prior$key, key)) {
      if (is.null(prior$json)) return(value)
      return(prior$json)
    }
    # Leave executable subtrees visible to htmlwidgets' callback discovery.
    fragment <- NULL
    if (!length(htmlwidgets::JSEvals(list(v = value)))) {
      wrapped <- do.call(htmlwidgets:::toJSON2, c(list(x = list(v = value)), args))
      fragment <- structure(substr(wrapped, 6L, nchar(wrapped) - 1L), class = "json")
    }
    previous[[slot]] <- list(key = key, json = fragment)
    if (is.null(fragment)) value else fragment
  }
})

.vi_widget_pre_render <- function(widget) {
  args <- attr(widget$x, "TOJSON_ARGS", exact = TRUE)
  if (!identical(args, vi_json_args()) || !is.null(attr(widget$x, "TOJSON_FUNC", exact = TRUE))) return(widget)
  fields <- c("title", "legend", "tooltip", "grid", "xAxis", "yAxis",
              "toolbox", "dataZoom", "media", "brush", "aria", "textStyle")
  series <- .vi_config_components(widget$x$option$series)
  if (length(series) && all(vapply(series, function(s) is.null(s$data), logical(1)))) fields <- c(fields, "series")
  for (field in intersect(fields, names(widget$x$option))) {
    widget$x$option[[field]] <- .vi_json_fragment(widget$x$option[[field]], field, args)
  }
  widget$x$controls <- .vi_json_fragment(widget$x$controls, "controls", args)
  widget
}
