.vi_contract_version <- "0.1.1"

vi_reject_foreign <- function(x) {
  if (inherits(x, "echarts4r") || inherits(x, "echarty")) {
    stop(
      "VisualizationIntelligence accepts a native ECharts option list. echarts4r and echarty objects are refused.",
      call. = FALSE
    )
  }
  invisible(x)
}

.vi_js <- function(...) {
  js <- htmlwidgets::JS(...)
  attr(js, "vi_library") <- TRUE
  js
}
.vi_authorize_handler <- function(handler) {
  if (isTRUE(attr(handler, "vi_library")) || isTRUE(attr(handler, "vi_authorized"))) return(handler)
  if (!isTRUE(.vi_trust_enabled())) {
    stop("VI_CALLBACK: executable JavaScript requires vi_config(trust = TRUE)", call. = FALSE)
  }
  attr(handler, "vi_authorized") <- TRUE
  handler
}
vi_as_handler <- function(handler) {
  if (inherits(handler, "JS_EVAL")) {
    return(.vi_authorize_handler(handler))
  }
  if (is.character(handler) && length(handler) == 1L && !is.na(handler) && nzchar(handler)) {
    if (!isTRUE(.vi_trust_enabled())) {
      stop("VI_CALLBACK: executable JavaScript requires vi_config(trust = TRUE)", call. = FALSE)
    }
    handler <- htmlwidgets::JS(handler)
    attr(handler, "vi_authorized") <- TRUE
    return(handler)
  }
  stop(
    "`handler` must be a JavaScript function string or htmlwidgets::JS().",
    call. = FALSE
  )
}
.vi_admit_javascript <- function(x) {
  if (inherits(x, "JS_EVAL")) return(.vi_authorize_handler(x))
  if (is.list(x) && !is.data.frame(x) && !inherits(x, "POSIXlt")) {
    mapped <- lapply(x, .vi_admit_javascript)
    mostattributes(mapped) <- attributes(x)
    return(mapped)
  }
  x
}
.vi_publish_javascript <- function(x) {
  if (inherits(x, "JS_EVAL")) {
    published <- htmlwidgets::JS(as.character(x))
    extra <- attributes(x)
    extra$vi_library <- NULL
    extra$vi_authorized <- NULL
    extra$class <- NULL
    for (n in names(extra)) attr(published, n) <- extra[[n]]
    return(published)
  }
  if (is.list(x) && !is.data.frame(x) && !inherits(x, "POSIXlt")) {
    mapped <- lapply(x, .vi_publish_javascript)
    mostattributes(mapped) <- attributes(x)
    return(mapped)
  }
  x
}

#' Mark a value so a length-one vector stays a JSON array.
#'
#' htmlwidgets serializes with jsonlite \code{auto_unbox = TRUE}. A length-one
#' atomic vector becomes a JSON scalar, which is what \code{yAxisIndex = 1L}
#' requires. A length-one data array must be a list so it stays a JSON array.
#'
#' @param x An unnamed vector or list. Data frames and named lists are refused.
#'   Names on an atomic vector are dropped so the value cannot become a JSON object.
#' @return An unnamed list, which htmlwidgets transmits as a JSON array.
#' @export
vi_array <- function(x) {
  if (is.data.frame(x)) {
    stop("`vi_array()` accepts a vector or a list.", call. = FALSE)
  }
  if (is.list(x)) {
    if (!is.null(names(x)) && any(nzchar(names(x)))) {
      stop("`vi_array()` accepts an unnamed list. A named list would become a JSON object.", call. = FALSE)
    }
    return(unname(x))
  }
  as.list(unname(x))
}

#' Describe a tabular payload for the renderer.
#'
#' @param dataset A data frame, a data.table, or an ECharts dataset list
#'   that already has \code{source}. \code{NULL} leaves the option unchanged.
#' @param id Optional ECharts dataset id. A single non-empty string, or \code{NULL}.
#' @param roles Opaque list reserved for analytical roles. The renderer stores
#'   it on the payload and does not copy it into the ECharts option.
#' @return A \code{vi_payload} list.
#' @export
vi_payload <- function(dataset = NULL, id = NULL, roles = NULL) {
  if (!is.null(id)) {
    if (!is.character(id) || length(id) != 1L || is.na(id) || !nzchar(id)) {
      stop("`id` must be a single non-empty string or NULL.", call. = FALSE)
    }
  }
  if (!is.null(roles) && (!is.list(roles) || is.data.frame(roles))) {
    stop("`roles` must be a list or NULL.", call. = FALSE)
  }
  structure(
    list(
      contract = "visualizationintelligence.payload",
      version = .vi_contract_version,
      dataset = dataset,
      id = id,
      roles = roles
    ),
    class = c("vi_payload", "list")
  )
}

#' Register one ECharts event handler outside the option tree.
#'
#' Character handlers become \code{htmlwidgets::JS()} here. The option tree
#' is not walked, and option strings are not evaluated.
#'
#' @param event ECharts event name, such as \code{"click"}.
#' @param handler JavaScript function string or \code{htmlwidgets::JS()}.
#' @param query Optional named list passed as the ECharts event query.
#'   An empty list is stored as \code{NULL}.
#' @return A handler record for \code{vi_controls(on = )}.
#' @export
vi_on <- function(event, handler, query = NULL) {
  if (!is.character(event) || length(event) != 1L || is.na(event) || !nzchar(event)) {
    stop("`event` must be a single non-empty string.", call. = FALSE)
  }
  if (!is.null(query) && (!is.list(query) || is.data.frame(query))) {
    stop("`query` must be a named list or NULL.", call. = FALSE)
  }
  if (!is.null(query) && length(query) > 0L &&
      (is.null(names(query)) || any(!nzchar(names(query))))) {
    stop("`query` must be a named list or NULL.", call. = FALSE)
  }
  if (is.list(query) && length(query) == 0L) {
    query <- NULL
  }
  list(
    event = event,
    handler = vi_as_handler(handler),
    query = query
  )
}

vi_normalize_on <- function(on) {
  if (!is.list(on) || is.data.frame(on)) {
    stop("`on` must be a vi_on() record or a list of them.", call. = FALSE)
  }
  # c(vi_on(), vi_on()) repeats event/handler/query. [[ ]] would keep only
  # the first handler, so duplicated names stop the call.
  record_names <- names(on)
  if (!is.null(record_names) && anyDuplicated(record_names) > 0L) {
    stop(
      "Pass handlers as list(vi_on(), vi_on()). c() merges records and drops handlers.",
      call. = FALSE
    )
  }
  if (!is.null(on[["event"]]) && !is.null(on[["handler"]])) {
    on <- list(on)
  }
  for (handler in on) {
    if (!is.list(handler) || is.null(handler[["event"]]) || is.null(handler[["handler"]])) {
      stop("Each `on` entry must be a vi_on() record.", call. = FALSE)
    }
    handler_names <- names(handler)
    if (!is.null(handler_names) && anyDuplicated(handler_names) > 0L) {
      stop(
        "Pass handlers as list(vi_on(), vi_on()). c() merges records and drops handlers.",
        call. = FALSE
      )
    }
    if (!inherits(handler[["handler"]], "JS_EVAL")) {
      stop("Each handler must be JavaScript. Use vi_on().", call. = FALSE)
    }
  }
  on
}

#' Widget controls kept separate from the ECharts option.
#'
#' @param renderer \code{"canvas"} or \code{"svg"}. This value is the
#'   \code{echarts.init} renderer. It overrides \code{init$renderer}.
#' @param theme Built-in or registered theme name passed to \code{echarts.init}.
#'   Omitted selects the package theme \code{vi}. \code{vi-dark} is the matching
#'   dark theme. \code{dark} remains the ECharts built-in. An explicit option
#'   field still overrides the theme.
#' @param on One \code{vi_on()} record, a list of them, or \code{NULL}.
#'   Combine records with \code{list()}, not \code{c()}.
#' @param register_theme A list with \code{name} and \code{theme}. The theme
#'   object is registered before \code{echarts.init}.
#' @param init Named list of extra \code{echarts.init} options.
#' @param group Shared identity-selection group. With connect=TRUE it also assigns \code{chart.group} for native ECharts action linking.
#' @param connect When \code{TRUE}, the widget sets \code{chart.group} and calls
#'   \code{echarts.connect(group)}. \code{TRUE} requires \code{group}.
#'   \code{NULL} is stored as \code{FALSE}. \code{FALSE} sets \code{chart.group}
#'   to an empty string so this chart leaves a connected group id.
#' @param update \code{"replace"} disposes and inits on each render.
#'   \code{"merge"} calls \code{setOption} with \code{notMerge = false} when a
#'   chart is already bound, then rebinds handlers. \code{"reset"} calls
#'   \code{setOption} with \code{notMerge = true} on that same chart when the
#'   renderer and theme are unchanged. \code{NULL} is \code{"replace"}.
#'   Merge and reset keep the renderer and theme from init.
#' @param replace_merge Component names passed as \code{replaceMerge} on a
#'   merge. \code{NULL} omits the field. One name is stored as a one-element
#'   list so the wire is a JSON array.
#' @param register_series One custom-series painter, a list of painters, or
#'   \code{NULL}. Each painter is a list with \code{name} and \code{render}.
#'   \code{render} is an \code{htmlwidgets::JS()} function. The widget calls
#'   \code{echarts.registerCustomSeries(name, render)} before
#'   \code{setOption}. A later series may set \code{renderItem} to that name.
#'   One painter is stored as a one-element list so the wire is a JSON array.
#'   A character string is refused and is not evaluated.
#' @return A \code{vi_controls} list. \code{version} stays \code{"0.1.1"}.
#'   \code{connect}, \code{update}, \code{replace_merge}, and
#'   \code{register_series} are additive rendering fields.
#' @export
vi_controls <- function(renderer = c("canvas", "svg"),
                        theme = NULL,
                        on = NULL,
                        register_theme = NULL,
                        init = NULL,
                        group = NULL,
                        connect = NULL,
                        update = NULL,
                        replace_merge = NULL,
                        register_series = NULL) {
  renderer <- match.arg(renderer)
  if (!is.null(theme)) {
    if (!is.character(theme) || length(theme) != 1L || is.na(theme) || !nzchar(theme)) {
      stop("`theme` must be a single non-empty string or NULL.", call. = FALSE)
    }
  }
  if (!is.null(on)) {
    on <- vi_normalize_on(on)
  }
  if (!is.null(register_theme)) {
    if (!is.list(register_theme) || is.data.frame(register_theme)) {
      stop("`register_theme` must be a list with `name` and `theme`.", call. = FALSE)
    }
    theme_name <- register_theme[["name"]]
    theme_object <- register_theme[["theme"]]
    if (!is.character(theme_name) || length(theme_name) != 1L ||
        is.na(theme_name) || !nzchar(theme_name)) {
      stop("`register_theme$name` must be a single non-empty string.", call. = FALSE)
    }
    if (!is.list(theme_object) || is.data.frame(theme_object)) {
      stop("`register_theme$theme` must be an ECharts theme list.", call. = FALSE)
    }
  }
  if (!is.null(init)) {
    if (!is.list(init) || is.data.frame(init)) {
      stop("`init` must be a named list or NULL.", call. = FALSE)
    }
    if (length(init) > 0L && (is.null(names(init)) || any(!nzchar(names(init))))) {
      stop("`init` must be a named list or NULL.", call. = FALSE)
    }
  }
  if (!is.null(group)) {
    if (!is.character(group) || length(group) != 1L || is.na(group) || !nzchar(group)) {
      stop("`group` must be a single non-empty string or NULL.", call. = FALSE)
    }
  }
  if (is.null(connect)) {
    connect <- FALSE
  } else if (!is.logical(connect) || length(connect) != 1L || is.na(connect)) {
    stop("`connect` must be TRUE, FALSE, or NULL.", call. = FALSE)
  }
  if (isTRUE(connect) && is.null(group)) {
    stop("`connect` TRUE requires `group`.", call. = FALSE)
  }
  if (is.null(update)) {
    update <- "replace"
  } else if (!is.character(update) || length(update) != 1L || is.na(update) ||
             !update %in% c("replace", "merge", "reset")) {
    stop("`update` must be \"replace\", \"merge\", \"reset\", or NULL.", call. = FALSE)
  }
  replace_merge <- vi_replace_merge(replace_merge)
  register_series <- vi_register_series(register_series)
  structure(
    list(
      contract = "visualizationintelligence.controls",
      version = .vi_contract_version,
      renderer = renderer,
      theme = theme,
      on = on,
      register_theme = register_theme,
      init = init,
      group = group,
      connect = connect,
      update = update,
      replace_merge = replace_merge,
      register_series = register_series
    ),
    class = c("vi_controls", "list")
  )
}

vi_replace_merge <- function(replace_merge) {
  if (is.null(replace_merge)) {
    return(NULL)
  }
  if (is.character(replace_merge)) {
    replace_merge <- as.list(replace_merge)
  }
  if (!is.list(replace_merge) || is.data.frame(replace_merge) || length(replace_merge) == 0L) {
    stop("`replace_merge` must name at least one ECharts component, or be NULL.", call. = FALSE)
  }
  replace_merge <- unname(replace_merge)
  for (item in replace_merge) {
    if (!is.character(item) || length(item) != 1L || is.na(item) || !nzchar(item)) {
      stop("`replace_merge` must contain non-empty component names.", call. = FALSE)
    }
  }
  component_names <- unlist(replace_merge, use.names = FALSE)
  if (anyDuplicated(component_names)) {
    stop("`replace_merge` names a component more than once.", call. = FALSE)
  }
  replace_merge
}

vi_register_series <- function(register_series) {
  if (is.null(register_series)) {
    return(NULL)
  }
  if (!is.list(register_series) || is.data.frame(register_series) || length(register_series) == 0L) {
    stop("`register_series` must name at least one custom series, or be NULL.", call. = FALSE)
  }
  # A single painter is list(name=, render=). A collection is a list of those.
  if (is.character(register_series[["name"]]) || inherits(register_series[["render"]], "JS_EVAL")) {
    register_series <- list(register_series)
  }
  register_series <- unname(register_series)
  series_names <- character(length(register_series))
  for (i in seq_along(register_series)) {
    item <- register_series[[i]]
    if (!is.list(item) || is.data.frame(item)) {
      stop("`register_series` must be a list of name and render records.", call. = FALSE)
    }
    series_name <- item[["name"]]
    render <- item[["render"]]
    if (!is.character(series_name) || length(series_name) != 1L ||
        is.na(series_name) || !nzchar(series_name)) {
      stop("`register_series` name must be a single non-empty string.", call. = FALSE)
    }
    if (!inherits(render, "JS_EVAL")) {
      stop("`register_series` render must be an htmlwidgets JavaScript function.", call. = FALSE)
    }
    if (!isTRUE(attr(render, "vi_library")) && !isTRUE(attr(render, "vi_authorized")) && !isTRUE(.vi_trust_enabled())) {
      stop("VI_CALLBACK: custom executable renderers require vi_config(trust = TRUE)", call. = FALSE)
    }
    if (!isTRUE(attr(render, "vi_library"))) attr(render, "vi_authorized") <- TRUE
    series_names[[i]] <- series_name
    register_series[[i]] <- list(name = series_name, render = render)
  }
  if (anyDuplicated(series_names)) {
    stop("`register_series` names a custom series more than once.", call. = FALSE)
  }
  register_series
}

vi_as_option <- function(option) {
  vi_reject_foreign(option)
  if (!is.list(option) || is.data.frame(option)) {
    stop("`option` must be a native ECharts option list.", call. = FALSE)
  }
  if (length(option) == 0L) {
    return(structure(list(), names = character(0)))
  }
  if (is.null(names(option)) || anyNA(names(option)) || any(!nzchar(names(option)))) {
    stop("`option` must be a named ECharts option list.", call. = FALSE)
  }
  option
}

vi_as_controls <- function(controls) {
  if (is.null(controls)) {
    return(vi_controls())
  }
  if (!inherits(controls, "vi_controls") &&
      !identical(controls[["contract"]], "visualizationintelligence.controls")) {
    stop("`controls` must be the result of vi_controls().", call. = FALSE)
  }
  controls
}

#' Pair a native ECharts option with widget controls.
#'
#' Indexes inside \code{option} are stored as supplied. This function does
#' not renumber axes, grids, or series.
#'
#' @param option Named list in native ECharts shape. Indexes are 0-based
#'   when ECharts itself uses 0-based indexes.
#' @param controls A \code{vi_controls()} value, or \code{NULL} for defaults.
#' @param metadata Optional supplied JSON-compatible metadata, retained separately from native options.
#' @return A \code{vi_chart} list with \code{option} and \code{controls}.
#' @export
vi_chart <- function(option, controls = NULL, metadata = NULL) {
  out<-structure(
    list(
      contract = "visualizationintelligence.chart",
      version = .vi_contract_version,
      option = .vi_admit_javascript(vi_as_option(option)),
      controls = .vi_admit_javascript(vi_as_controls(controls))
    ),
    class = c("vi_chart", "list")
  )
  if(!is.null(metadata)){
    if(!is.list(metadata)||is.data.frame(metadata))stop("metadata requires a supplied object list",call.=FALSE)
    vi_reject_nonfinite(metadata);out$metadata<-data.table::copy(metadata)
  }
  out
}

#' Print a payload.
#'
#' @param x Object to print.
#' @param ... Ignored.
#' @export
print.vi_payload <- function(x, ...) {
  cat("visualizationintelligence.payload ", x[["version"]], "\n", sep = "")
  invisible(x)
}

#' Print controls.
#'
#' @param x Object to print.
#' @param ... Ignored.
#' @export
print.vi_controls <- function(x, ...) {
  cat("visualizationintelligence.controls ", x[["version"]], "\n", sep = "")
  invisible(x)
}

#' Print a chart specification.
#'
#' @param x Object to print.
#' @param ... Ignored.
#' @export
print.vi_chart <- function(x, ...) {
  cat("visualizationintelligence.chart ", x[["version"]], "\n", sep = "")
  invisible(x)
}
