# Schema metadata is generated from the pinned ECharts 6.1.0 declarations.
# tools/extract_echarts_option_schema.py is the generator. The installed JSON
# is the runtime authority. Missing declaration nodes stay unchecked so a
# schema gap does not reject a real ECharts value.

.vi_cfg_env <- new.env(parent = emptyenv())

.vi_cfg_schema <- function() {
  if (!is.null(.vi_cfg_env$schema)) {
    return(.vi_cfg_env$schema)
  }
  path <- system.file("schema", "echarts-option-6.1.0.json", package = "VisualizationIntelligence")
  if (!nzchar(path)) {
    stop("CONFIG_SCHEMA: the ECharts 6.1.0 option schema is not installed.", call. = FALSE)
  }
  schema <- jsonlite::fromJSON(path, simplifyVector = FALSE, simplifyDataFrame = FALSE)
  if (!identical(schema$echarts, "6.1.0") || !identical(schema$root, "EChartsOption")) {
    stop("CONFIG_SCHEMA: expected the ECharts 6.1.0 option schema.", call. = FALSE)
  }
  .vi_cfg_env$schema <- schema
  schema
}

.vi_cfg_chr <- function(x) {
  if (is.null(x) || !length(x)) character() else as.character(unlist(x, use.names = FALSE))
}

.vi_cfg_component_keys <- function() {
  if (!is.null(.vi_cfg_env$components)) {
    return(.vi_cfg_env$components)
  }
  schema <- .vi_cfg_schema()
  keys <- schema$nodes[[schema$root]]$keys
  keep <- names(keys)[vapply(keys, function(spec) isTRUE(spec$component_array), logical(1))]
  .vi_cfg_env$components <- keep
  keep
}

#' Describe the installed ECharts option schema.
#'
#' @return ECharts version, schema source, root keys, and series type names.
#' @export
vi_config_schema <- function() {
  schema <- .vi_cfg_schema()
  list(
    echarts = schema$echarts,
    source = schema$source,
    root = schema$root,
    root_keys = sort(names(schema$nodes[[schema$root]]$keys)),
    series_types = sort(names(schema$series_types))
  )
}

.node_names_for <- function(schema, spec) {
  refs <- .vi_cfg_chr(spec$refs)
  refs[refs %in% c("ECUnitOption", "ECBasicOption")] <- schema$root
  if (!is.null(spec$node) && nzchar(spec$node)) refs <- c(refs, spec$node)
  unique(refs)
}

#' List known option keys for a component or series type.
#'
#' @param component A root component name such as \code{"tooltip"}, or NULL for
#'   the root option keys.
#' @param series_type A series type such as \code{"line"}. Used when
#'   \code{component} is NULL or \code{"series"}.
#' @return A sorted character vector of schema keys. This is metadata, not an
#'   argument list.
#' @export
vi_config_keys <- function(component = NULL, series_type = NULL) {
  schema <- .vi_cfg_schema()
  if (!is.null(series_type)) {
    if (!is.character(series_type) || length(series_type) != 1L || is.na(series_type)) {
      stop("CONFIG_SCHEMA: series_type must be one series type name.", call. = FALSE)
    }
  }
  if (is.null(component) || identical(component, "series")) {
    if (!is.null(series_type)) {
      node <- schema$series_types[[series_type]]
      if (is.null(node)) {
        stop("CONFIG_SCHEMA: unknown series type.", call. = FALSE)
      }
      return(sort(names(schema$nodes[[node]]$keys)))
    }
    if (identical(component, "series")) {
      return(sort(names(schema$nodes[[schema$series_any]]$keys)))
    }
    return(sort(names(schema$nodes[[schema$root]]$keys)))
  }
  if (!is.character(component) || length(component) != 1L || is.na(component) || !nzchar(component)) {
    stop("CONFIG_SCHEMA: component must be one option name.", call. = FALSE)
  }
  root_keys <- schema$nodes[[schema$root]]$keys
  spec <- root_keys[[component]]
  if (is.null(spec)) {
    if (!is.null(schema$nodes[[component]])) {
      return(sort(names(schema$nodes[[component]]$keys)))
    }
    stop("CONFIG_SCHEMA: unknown component.", call. = FALSE)
  }
  keys <- character()
  for (name in .node_names_for(schema, spec)) {
    node <- schema$nodes[[name]]
    if (!is.null(node)) keys <- union(keys, names(node$keys))
  }
  sort(keys)
}

.vi_cfg_report_new <- function() {
  report <- new.env(parent = emptyenv())
  report$conflicts <- list()
  report$invalid <- list()
  report$cleared <- character()
  report$unknown <- character()
  report$displaced <- list()
  report$winners <- new.env(parent = emptyenv())
  report$axis_seed <- NULL
  report$series_seed <- NULL
  report
}

.vi_cfg_push <- function(report, field, value) {
  items <- report[[field]]
  items[[length(items) + 1L]] <- value
  report[[field]] <- items
  invisible(value)
}

.vi_cfg_kinds_of <- function(schema, spec) {
  kinds <- .vi_cfg_chr(spec$kinds)
  for (name in .node_names_for(schema, spec)) {
    node <- schema$nodes[[name]]
    if (!is.null(node$primitives)) kinds <- union(kinds, .vi_cfg_chr(node$primitives))
  }
  kinds
}

.vi_cfg_hostile <- function(value) {
  if (is.null(value) || inherits(value, c("JS_EVAL", "vi_null", "vi_clear", "Date", "POSIXt", "difftime"))) {
    return(NULL)
  }
  if (is.data.frame(value)) return("tabular values are not ECharts options")
  if (is.factor(value)) return("factors are not ECharts values")
  if (inherits(value, "integer64")) return("integer64 is not an ECharts value")
  if (!is.null(dim(value))) return("matrices and arrays are not flattened into options")
  if (is.function(value) || is.language(value) || is.environment(value) || is.raw(value) || is.complex(value)) {
    return("this R value cannot be an ECharts option")
  }
  if (is.list(value)) {
    for (child in value) {
      reason <- .vi_cfg_hostile(child)
      if (!is.null(reason)) return(reason)
    }
  }
  NULL
}

.vi_cfg_atomic_kind <- function(value) {
  if (inherits(value, "JS_EVAL")) return("function")
  if (inherits(value, c("Date", "POSIXt", "difftime"))) return("date")
  if (is.character(value)) return("string")
  if (is.numeric(value)) return("number")
  if (is.logical(value)) return("boolean")
  NA_character_
}

.vi_cfg_kind_ok <- function(kind, kinds, spec = list()) {
  if (is.na(kind)) return(FALSE)
  if ("any" %in% kinds || !length(kinds)) return(TRUE)
  if (identical(kind, "date")) return(any(c("string", "number") %in% kinds))
  if (identical(kind, "function") && any(grepl("Callback|Func|Easing", .vi_cfg_chr(spec$refs)))) return(TRUE)
  kind %in% kinds
}

.vi_cfg_validate_object <- function(value, node_names, schema, path, report, allow_unknown) {
  node_names <- unique(node_names)
  known <- FALSE
  open <- FALSE
  for (name in node_names) {
    node <- schema$nodes[[name]]
    if (is.null(node)) next
    known <- TRUE
    if (isTRUE(node$open)) open <- TRUE
  }
  if (!known) return(invisible(NULL))
  if (is.null(names(value))) return(invisible(NULL))
  for (nm in names(value)) {
    child <- if (nzchar(path)) paste0(path, ".", nm) else nm
    spec <- NULL
    for (name in node_names) {
      node <- schema$nodes[[name]]
      if (!is.null(node$keys[[nm]])) {
        spec <- node$keys[[nm]]
        break
      }
    }
    if (is.null(spec)) {
      if (open || allow_unknown) {
        report$unknown <- c(report$unknown, child)
      } else {
        .vi_cfg_push(report, "invalid", list(path = child, reason = "unknown option"))
      }
      next
    }
    .vi_cfg_validate_value(value[[nm]], spec, schema, child, report, allow_unknown, nm)
  }
  invisible(NULL)
}

.vi_cfg_validate_series_element <- function(element, schema, path, report, allow_unknown) {
  if (is.null(element) || inherits(element, "vi_null")) return(invisible(NULL))
  if (!.vi_cfg_is_object(element)) {
    .vi_cfg_push(report, "invalid", list(path = path, reason = "series element must be an option object"))
    return(invisible(NULL))
  }
  node_name <- schema$series_any
  type <- element[["type"]]
  if (is.character(type) && length(type) == 1L && !is.na(type) && nzchar(type)) {
    mapped <- schema$series_types[[type]]
    if (is.null(mapped)) {
      .vi_cfg_push(report, "invalid", list(path = paste0(path, ".type"), reason = paste("unknown series type", type)))
    } else {
      node_name <- mapped
    }
  }
  .vi_cfg_validate_object(element, node_name, schema, path, report, allow_unknown)
}

.vi_cfg_validate_value <- function(value, spec, schema, path, report, allow_unknown, key = NULL) {
  if (is.null(value) || inherits(value, "vi_null")) return(invisible(NULL))
  reason <- .vi_cfg_hostile(value)
  if (!is.null(reason)) {
    .vi_cfg_push(report, "invalid", list(path = path, reason = reason))
    return(invisible(NULL))
  }
  if (is.atomic(value) && any(is.infinite(value) | is.nan(value))) {
    .vi_cfg_push(report, "invalid", list(path = path, reason = "non-finite numbers are refused"))
    return(invisible(NULL))
  }
  if (isTRUE(spec$any) && !length(.node_names_for(schema, spec))) {
    if (is.list(value) && !.vi_cfg_is_atomic_list(value)) {
      .vi_cfg_validate_unchecked(value, schema, path, report, allow_unknown)
    }
    return(invisible(NULL))
  }
  if (identical(key, "series")) {
    elements <- if (.vi_cfg_is_object(value)) list(value) else value
    if (!is.list(elements)) {
      .vi_cfg_push(report, "invalid", list(path = path, reason = "series must be an option object or array"))
      return(invisible(NULL))
    }
    for (i in seq_along(elements)) {
      .vi_cfg_validate_series_element(elements[[i]], schema, paste0(path, "[", i - 1L, "]"), report, allow_unknown)
    }
    return(invisible(NULL))
  }
  kinds <- .vi_cfg_kinds_of(schema, spec)
  if (is.atomic(value) || inherits(value, c("JS_EVAL", "Date", "POSIXt", "difftime"))) {
    kind <- .vi_cfg_atomic_kind(value)
    if (!inherits(value, "JS_EVAL") && is.atomic(value) && length(value) > 1L && !isTRUE(spec$array)) {
      .vi_cfg_push(report, "invalid", list(path = path, reason = "expected a single value"))
      return(invisible(NULL))
    }
    if (!.vi_cfg_kind_ok(kind, kinds, spec)) {
      .vi_cfg_push(report, "invalid", list(path = path, reason = "value does not match the option schema"))
    }
    return(invisible(NULL))
  }
  nodes <- .node_names_for(schema, spec)
  if (.vi_cfg_is_object(value)) {
    if (length(nodes)) {
      .vi_cfg_validate_object(value, nodes, schema, path, report, allow_unknown)
    }
    return(invisible(NULL))
  }
  if (is.list(value)) {
    if (!isTRUE(spec$array) && !isTRUE(spec$any)) {
      .vi_cfg_push(report, "invalid", list(path = path, reason = "expected an option object"))
      return(invisible(NULL))
    }
    if (isTRUE(spec$component_array) || (length(nodes) && all(vapply(value, .vi_cfg_is_object, logical(1))))) {
      for (i in seq_along(value)) {
        child <- paste0(path, "[", i - 1L, "]")
        if (.vi_cfg_is_object(value[[i]]) && length(nodes)) {
          .vi_cfg_validate_object(value[[i]], nodes, schema, child, report, allow_unknown)
        }
      }
    }
  }
  invisible(NULL)
}

.vi_cfg_validate_unchecked <- function(value, schema, path, report, allow_unknown) {
  if (.vi_cfg_is_object(value)) {
    for (nm in names(value)) {
      child <- if (nzchar(path)) paste0(path, ".", nm) else nm
      .vi_cfg_validate_value(value[[nm]], list(any = TRUE), schema, child, report, allow_unknown, nm)
    }
  } else if (is.list(value)) {
    for (i in seq_along(value)) {
      .vi_cfg_validate_value(value[[i]], list(any = TRUE), schema, paste0(path, "[", i - 1L, "]"), report, allow_unknown, NULL)
    }
  }
  invisible(NULL)
}

.vi_cfg_is_atomic_list <- function(value) {
  is.atomic(value) || inherits(value, c("JS_EVAL", "Date", "POSIXt", "difftime"))
}

.vi_cfg_validate_root <- function(option, schema, report, allow_unknown) {
  if (!.vi_cfg_is_object(option) && !(is.list(option) && length(option) == 0L)) {
    .vi_cfg_push(report, "invalid", list(path = "", reason = "option must be a named list"))
    return(invisible(report))
  }
  if (length(option) == 0L) return(invisible(report))
  .vi_cfg_validate_object(option, schema$root, schema, "", report, allow_unknown)
  invisible(report)
}

.vi_cfg_report_list <- function(report, explicit_null = character()) {
  winners <- as.list(report$winners)
  list(
    conflicts = report$conflicts,
    invalid = report$invalid,
    cleared = sort(unique(report$cleared)),
    explicit_null = sort(unique(explicit_null)),
    unknown = sort(unique(report$unknown)),
    displaced = report$displaced,
    winners = winners[sort(names(winners))]
  )
}

#' Validate a native ECharts option against the pinned schema.
#'
#' @param option A named ECharts option list.
#' @param allow_unknown When TRUE, keys that are absent from the schema are
#'   reported and kept. When FALSE, those keys are invalid.
#' @param on_invalid \code{"refuse"} stops. \code{"report"} returns the findings.
#' @return A \code{vi_config_report}. The option is not modified.
#' @export
vi_config_validate <- function(option, allow_unknown = FALSE, on_invalid = c("refuse", "report")) {
  on_invalid <- match.arg(on_invalid)
  if (!is.logical(allow_unknown) || length(allow_unknown) != 1L || is.na(allow_unknown)) {
    stop("CONFIG_SCHEMA: allow_unknown must be TRUE or FALSE.", call. = FALSE)
  }
  report <- .vi_cfg_report_new()
  .vi_cfg_validate_root(option, .vi_cfg_schema(), report, allow_unknown)
  out <- .vi_cfg_report_list(report)
  if (identical(on_invalid, "refuse") && length(out$invalid)) {
    stop(paste0("CONFIG_INVALID: ", paste(vapply(out$invalid, function(item) {
      paste(item$path, item$reason)
    }, character(1)), collapse = "; ")), call. = FALSE)
  }
  structure(out, class = c("vi_config_report", "list"))
}
