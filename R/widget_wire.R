.vi_prepare_widget_wire <- function(value) {
  vi_reject_nonfinite(value)
  callbacks <- list()
  publish <- function(x, path) {
    if (inherits(x, "JS_EVAL")) {
      admitted <- .vi_authorize_handler(x)
      if (isTRUE(attr(admitted, "vi_library")) || isTRUE(attr(admitted, "vi_authorized")))
        callbacks[[length(callbacks)+1L]] <<- list(path=path,handler=admitted)
      return(.vi_publish_javascript(admitted))
    }
    if (!is.list(x) || is.data.frame(x) || inherits(x, "POSIXlt")) return(x)
    if (is.object(x)) {
      admitted <- .vi_admit_javascript(x)
      for (cb in .vi_message_callbacks(admitted)) {
        cb$path <- c(path,cb$path)
        callbacks[[length(callbacks)+1L]] <<- cb
      }
      return(.vi_publish_javascript(admitted))
    }
    fields <- names(x)
    mapped <- lapply(seq_along(x), function(i) {
      item <- x[[i]]
      if (!is.list(item) && !inherits(item, "JS_EVAL")) return(item)
      key <- if (length(fields) && !is.na(fields[i]) && nzchar(fields[i])) fields[i] else i
      publish(item,c(path,list(key)))
    })
    names(mapped) <- fields
    mostattributes(mapped) <- attributes(x)
    mapped
  }
  data <- publish(value,list())
  list(data=data,callbacks=callbacks)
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
