# htmlwidgets 1.6.4 reads TOJSON_ARGS only from a child named x
# (the createPayload object). toJSON(widget$x) otherwise keeps the
# 16-digit default. Honor the attribute on the data object itself.
.onLoad <- function(libname, pkgname) {
  ns <- asNamespace("htmlwidgets")
  current <- get("toJSON", envir = ns)
  if (isTRUE(attr(current, "vi_wrapped"))) {
    return(invisible())
  }
  original <- current
  wrapped <- function(x) {
    args <- attr(x, "TOJSON_ARGS", exact = TRUE)
    if (is.list(x) && !is.null(args) && !("x" %in% names(x))) {
      return(do.call(get("toJSON2", envir = ns), c(list(x = x), args)))
    }
    original(x)
  }
  attr(wrapped, "vi_wrapped") <- TRUE
  unlockBinding("toJSON", ns)
  assign("toJSON", wrapped, envir = ns)
  lockBinding("toJSON", ns)
  invisible()
}
