.vi_prepare_widget_wire <- function(value) {
  vi_reject_nonfinite(value)
  admitted <- .vi_admit_javascript(value)
  list(data = .vi_publish_javascript(admitted), callbacks = .vi_message_callbacks(admitted))
}

# One bounded presentation entry per R process. Always admit the changing
# data and scale, including their callbacks, before publishing them.
.vi_widget_wire <- local({
  last_key <- NULL
  last_wire <- NULL
  function(option, controls) {
    value <- list(option = option, controls = controls)
    if (is.null(option$dataset) || anyDuplicated(names(option)) ||
        any(vapply(.vi_config_components(option$series), function(s) !is.null(s$data), logical(1)))) {
      return(.vi_prepare_widget_wire(value))
    }
    dynamic <- intersect(c("dataset", "visualMap"), names(option))
    fields <- option[dynamic]
    value$option[dynamic] <- rep(list(NULL), length(dynamic))
    key <- serialize(list(value, .vi_trust_enabled()), NULL, version = 2)
    if (length(key) > 131072L) return(.vi_prepare_widget_wire(list(option = option, controls = controls)))
    if (!identical(key, last_key)) {
      last_wire <<- .vi_prepare_widget_wire(value)
      last_key <<- key
    }
    changed <- .vi_prepare_widget_wire(fields)
    # Callback order and paths must be those of the complete native option.
    if (length(changed$callbacks)) return(.vi_prepare_widget_wire(list(option = option, controls = controls)))
    out <- data.table::copy(last_wire)
    out$data$option[dynamic] <- changed$data
    out
  }
})
