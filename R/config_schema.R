# Schema metadata is generated from the pinned ECharts 6.1.0 declarations.
# dev/tools/extract_echarts_option_schema.py is the generator. The installed JSON
# is the runtime authority. Missing declaration nodes stay unchecked so a
# schema gap does not reject a real ECharts value.

.vi_cfg_env <- new.env(parent = emptyenv())

.vi_cfg_image_current <- function() {
  if (is.null(.vi_cfg_env$image_current)) {
    path <- system.file("schema", "echarts-option-6.1.0.json", package = "PlotEngine", mustWork = TRUE)
    .vi_cfg_env$image_current <- identical(unname(tools::md5sum(path)), .pe_compiled_schema_md5)
  }
  .vi_cfg_env$image_current
}

.vi_cfg_header <- function() {
  if (.vi_cfg_image_current()) .pe_schema_header else .vi_cfg_schema()
}

.vi_cfg_record <- function(section, name) {
  if (is.null(name)) return(NULL)
  if (!.vi_cfg_image_current()) {
    schema <- .vi_cfg_schema()
    table <- switch(section, nodes = schema$nodes, parameters = schema$public_api$constructors,
                    constructors = schema$public_api$interface$constructors,
                    operations = schema$public_api$interface$operations)
    return(table[[name]])
  }
  key <- paste(section, name, sep = "/")
  cached <- .vi_cfg_env[[key]]
  if (!is.null(cached)) return(cached)
  bytes <- .pe_schema_records[[section]][[name]]
  if (is.null(bytes)) return(NULL)
  value <- unserialize(memDecompress(bytes, "gzip"))
  .vi_cfg_env[[key]] <- value
  value
}

.vi_cfg_schema <- function() {
  if (!is.null(.vi_cfg_env$schema)) return(.vi_cfg_env$schema)
  if (.vi_cfg_image_current()) {
    unpack <- function(section) lapply(.pe_schema_records[[section]], function(bytes)
      unserialize(memDecompress(bytes, "gzip")))
    schema <- .pe_schema_header
    schema$nodes <- unpack("nodes")
    schema$public_api$constructors <- unpack("parameters")
    schema$public_api$interface$constructors <- unpack("constructors")
    schema$public_api$interface$operations <- unpack("operations")
  } else {
    path <- system.file("schema", "echarts-option-6.1.0.json", package = "PlotEngine", mustWork = TRUE)
    schema <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  }
  if (!identical(schema$echarts, "6.1.0") || !identical(schema$root, "EChartsOption")) {
    stop("CONFIG_SCHEMA: expected the ECharts 6.1.0 option schema.", call. = FALSE)
  }
  .vi_cfg_env$schema <- schema
  schema
}

.vi_cfg_validation_schema <- function() {
  if (!.vi_cfg_image_current()) return(.vi_cfg_schema())
  if (is.null(.vi_cfg_env$validation_schema)) {
    header <- .vi_cfg_header()
    header$nodes <- new.env(hash=TRUE,parent=emptyenv())
    .vi_cfg_env$validation_schema <- header
  }
  .vi_cfg_env$validation_schema
}

.vi_cfg_node <- function(schema, name) {
  nodes <- schema$nodes
  node <- nodes[[name]]
  if (!is.null(node) || !is.environment(nodes)) return(node)
  node <- .vi_cfg_record("nodes", name)
  if (!is.null(node)) nodes[[name]] <- node
  node
}

.vi_cfg_chr <- function(x) {
  if (is.null(x) || !length(x)) character() else as.character(unlist(x, use.names = FALSE))
}

.vi_cfg_component_keys <- function() {
  if (!is.null(.vi_cfg_env$components)) {
    return(.vi_cfg_env$components)
  }
  keys <- .vi_cfg_record("nodes", .vi_cfg_header()$root)$keys
  keep <- names(keys)[vapply(keys, function(spec) isTRUE(spec$component_array), logical(1))]
  .vi_cfg_env$components <- keep
  keep
}

#' Describe the installed ECharts option schema.
#'
#' @return ECharts version, schema source, root keys, and series type names.
vi_config_schema <- function() {
  schema <- .vi_cfg_header()
  list(
    echarts = schema$echarts,
    source = schema$source,
    root = schema$root,
    root_keys = sort(names(.vi_cfg_record("nodes", schema$root)$keys)),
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
vi_config_keys <- function(component = NULL, series_type = NULL) {
  schema <- .vi_cfg_validation_schema()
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
      return(sort(names(.vi_cfg_node(schema, node)$keys)))
    }
    if (identical(component, "series")) {
      return(sort(names(.vi_cfg_node(schema, schema$series_any)$keys)))
    }
    return(sort(names(.vi_cfg_node(schema, schema$root)$keys)))
  }
  if (!is.character(component) || length(component) != 1L || is.na(component) || !nzchar(component)) {
    stop("CONFIG_SCHEMA: component must be one option name.", call. = FALSE)
  }
  root_keys <- .vi_cfg_node(schema, schema$root)$keys
  spec <- root_keys[[component]]
  if (is.null(spec)) {
    if (!is.null(.vi_cfg_node(schema, component))) {
      return(sort(names(.vi_cfg_node(schema, component)$keys)))
    }
    stop("CONFIG_SCHEMA: unknown component.", call. = FALSE)
  }
  keys <- character()
  for (name in .node_names_for(schema, spec)) {
    node <- .vi_cfg_node(schema, name)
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
  # The parent env records leaf arrays. Branch and family envs say which
  # paths already have descendants, so a childless assignment does not scan
  # every winner. A missing attribute keeps the full scan.
  winners <- new.env(parent = new.env(parent = emptyenv()))
  attr(winners, "branches") <- new.env(parent = emptyenv())
  attr(winners, "families") <- new.env(parent = emptyenv())
  report$winners <- winners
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
    node <- .vi_cfg_node(schema, name)
    if (!is.null(node$primitives)) kinds <- union(kinds, .vi_cfg_chr(node$primitives))
  }
  kinds
}

.vi_cfg_hostile <- function(value) {
  if (is.list(value) && .Call(C_pe_plain_option, value)) return(NULL)
  # Named option records cannot be tuple grids. Only their nonprimitive
  # members need the class, array and reference checks below.
  if (typeof(value) == "list" && !is.object(value) && is.null(dim(value)) &&
      length(names(value)) && all(nzchar(names(value)))) {
    for (child in value) {
      if (is.null(attributes(child)) && typeof(child) %in% c("double","integer","logical","character")) next
      reason <- .vi_cfg_hostile(child)
      if (!is.null(reason)) return(reason)
    }
    return(NULL)
  }
  if (is.null(attributes(value)) && typeof(value) %in% c("double","integer","logical","character"))
    return(NULL)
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
    if (.vi_cfg_is_tuple_grid(value) || .vi_cfg_is_scalar_array(value)) return(NULL)
    for (child in value) {
      if (is.null(attributes(child)) && typeof(child) %in% c("double","integer","logical","character")) next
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

# A type alias such as ModelFinderIndexQuery may accept an array while the
# property spec itself only stores the alias reference.
.vi_cfg_may_array <- function(schema, spec) {
  if (isTRUE(spec$array)) return(TRUE)
  for (name in .node_names_for(schema, spec)) {
    node <- .vi_cfg_node(schema, name)
    if (!is.null(node) && isTRUE(node$array)) return(TRUE)
  }
  FALSE
}

# Array elements use the declared array alternative. Scalar alternatives such
# as "all" stay valid for a length-one value and are not implied for an array.
.vi_cfg_array_kinds <- function(schema, spec) {
  if (isTRUE(spec$array) && length(.vi_cfg_chr(spec$kinds))) return(NULL)
  kinds <- character()
  found <- FALSE
  for (name in .node_names_for(schema, spec)) {
    node <- .vi_cfg_node(schema, name)
    if (is.null(node) || is.null(node$array_kinds)) next
    found <- TRUE
    kinds <- union(kinds, .vi_cfg_chr(node$array_kinds))
  }
  if (!found) return(NULL)
  kinds
}

.vi_cfg_nested <- function(schema, spec) {
  if (isTRUE(spec$nested)) return(TRUE)
  for (name in .node_names_for(schema, spec)) {
    node <- .vi_cfg_node(schema, name)
    if (!is.null(node) && isTRUE(node$nested)) return(TRUE)
  }
  FALSE
}

.vi_cfg_nested_kinds <- function(schema, spec) {
  kinds <- .vi_cfg_chr(spec$nested_kinds)
  for (name in .node_names_for(schema, spec)) {
    node <- .vi_cfg_node(schema, name)
    if (!is.null(node$nested_kinds)) kinds <- union(kinds, .vi_cfg_chr(node$nested_kinds))
  }
  kinds
}

.vi_cfg_nested_refs <- function(schema, spec) {
  refs <- .vi_cfg_chr(spec$nested_refs)
  for (name in .node_names_for(schema, spec)) {
    node <- .vi_cfg_node(schema, name)
    if (!is.null(node$nested_refs)) refs <- union(refs, .vi_cfg_chr(node$nested_refs))
  }
  refs
}

# A flat primitive array is number[] or string[]. number[][] and an array of
# option objects are not flat primitive arrays.
.vi_cfg_flat_primitive_array <- function(schema, spec) {
  if (.vi_cfg_nested(schema, spec) && !length(.vi_cfg_chr(spec$kinds)) && is.null(.vi_cfg_array_kinds(schema, spec))) {
    return(FALSE)
  }
  if (!is.null(.vi_cfg_array_kinds(schema, spec))) return(TRUE)
  if (isTRUE(spec$array) && length(.vi_cfg_chr(spec$kinds))) return(TRUE)
  if (isTRUE(spec$array) && length(.vi_cfg_kinds_of(schema, spec)) && !.vi_cfg_nested(schema, spec)) return(TRUE)
  FALSE
}

.vi_cfg_nested_only <- function(schema, spec) {
  .vi_cfg_nested(schema, spec) &&
    !length(.vi_cfg_chr(spec$kinds)) &&
    is.null(.vi_cfg_array_kinds(schema, spec)) &&
    !length(.vi_cfg_kinds_of(schema, spec))
}

# An object is a legal value only when a referenced declaration has keys or
# an open index signature. A primitive alias is not an object alternative.
.vi_cfg_object_alternative <- function(schema, spec) {
  for (name in .node_names_for(schema, spec)) {
    node <- .vi_cfg_node(schema, name)
    if (is.null(node)) next
    if (isTRUE(node$open) || length(node$keys)) return(TRUE)
  }
  FALSE
}

.vi_cfg_schema_gap <- function(schema, spec) {
  names <- .node_names_for(schema, spec)
  length(names) > 0L && any(vapply(names, function(name) is.null(.vi_cfg_node(schema, name)), logical(1)))
}

.vi_cfg_validate_object <- function(value, node_names, schema, path, report, allow_unknown) {
  node_names <- unique(node_names)
  known <- FALSE
  open <- FALSE
  for (name in node_names) {
    node <- .vi_cfg_node(schema, name)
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
      node <- .vi_cfg_node(schema, name)
      if (!is.null(node$keys[[nm]])) {
        spec <- node$keys[[nm]]
        break
      }
    }
    if (is.null(spec)) {
      if (open || allow_unknown) {
        if(open).vi_cfg_validate_value(value[[nm]],list(any=TRUE),schema,child,report,allow_unknown,nm)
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

.vi_cfg_nonfinite <- function(value) {
  if (is.atomic(value) && any(is.infinite(value) | is.nan(value))) {
    return("non-finite numbers are refused")
  }
  if (is.list(value)) for (element in value) {
    reason <- .vi_cfg_nonfinite(element)
    if (!is.null(reason)) return(reason)
  }
  NULL
}

.vi_cfg_validate_inner_array <- function(value, inner, refs, schema, path, report, allow_unknown, spec) {
  for (i in seq_along(value)) {
    item <- value[[i]]
    child <- paste0(path, "[", i - 1L, "]")
    if (is.null(item) || inherits(item, "vi_null")) next
    reason <- .vi_cfg_nonfinite(item)
    if (!is.null(reason)) {
      .vi_cfg_push(report, "invalid", list(path = child, reason = reason))
      next
    }
    if (.vi_cfg_is_object(item)) {
      if (length(refs)) {
        .vi_cfg_validate_object(item, refs, schema, child, report, allow_unknown)
      } else {
        .vi_cfg_push(report, "invalid", list(path = child, reason = "value does not match the option schema"))
      }
      next
    }
    if (is.atomic(item) && length(item) == 1L) {
      if (!length(inner) || !.vi_cfg_kind_ok(.vi_cfg_atomic_kind(item), inner, spec)) {
        .vi_cfg_push(report, "invalid", list(path = child, reason = "value does not match the option schema"))
      }
      next
    }
    .vi_cfg_push(report, "invalid", list(path = child, reason = "expected a single value"))
  }
  invisible(NULL)
}

.vi_cfg_validate_nested_list <- function(value, spec, schema, path, report, allow_unknown) {
  inner <- .vi_cfg_nested_kinds(schema, spec)
  flat <- .vi_cfg_array_kinds(schema, spec)
  if (is.null(flat)) flat <- .vi_cfg_chr(spec$kinds)
  if (!length(flat)) flat <- .vi_cfg_kinds_of(schema, spec)
  refs <- .vi_cfg_nested_refs(schema, spec)
  if (.vi_cfg_is_tuple_grid(value)) {
    raw <- unlist(value, use.names = FALSE)
    lens <- lengths(value, use.names = FALSE)
    if ((is.numeric(raw) || is.character(raw) || is.logical(raw)) && length(raw) == sum(lens) &&
        !(is.numeric(raw) && any(is.infinite(raw) | is.nan(raw)))) {
      kind <- if (is.numeric(raw)) "number" else if (is.character(raw)) "string" else "boolean"
      use <- if (length(inner)) inner else flat
      if (!length(use) || .vi_cfg_kind_ok(kind, use, spec)) return(invisible(NULL))
    }
  }
  for (i in seq_along(value)) {
    element <- value[[i]]
    child <- paste0(path, "[", i - 1L, "]")
    if (is.null(element) || inherits(element, "vi_null")) next
    reason <- .vi_cfg_nonfinite(element)
    if (!is.null(reason)) {
      .vi_cfg_push(report, "invalid", list(path = child, reason = reason))
      next
    }
    if (.vi_cfg_is_object(element)) {
      .vi_cfg_push(report, "invalid", list(path = child, reason = "value does not match the option schema"))
      next
    }
    if (is.atomic(element) && length(element) > 1L) {
      if (!length(inner) || !.vi_cfg_kind_ok(.vi_cfg_atomic_kind(element), inner, spec)) {
        .vi_cfg_push(report, "invalid", list(path = child, reason = "value does not match the option schema"))
      }
      next
    }
    if (is.list(element)) {
      .vi_cfg_validate_inner_array(element, inner, refs, schema, child, report, allow_unknown, spec)
      next
    }
    if (!length(flat) || !.vi_cfg_kind_ok(.vi_cfg_atomic_kind(element), flat, spec)) {
      .vi_cfg_push(report, "invalid", list(path = child, reason = "value does not match the option schema"))
    }
  }
  invisible(NULL)
}

# The property itself is an array of one type that is both a primitive and an
# object. Dimension names and matrix cell values use that form. A union of
# separate nodes, such as tooltip.position, does not. An alias that carries
# its own array flag, such as a model finder, does not.
.vi_cfg_primitive_object_array <- function(schema, spec) {
  if (.vi_cfg_nested(schema, spec)) return(FALSE)
  for (name in .node_names_for(schema, spec)) {
    node <- .vi_cfg_node(schema, name)
    if (is.null(node)) next
    if (length(.vi_cfg_chr(node$primitives)) && length(node$keys)) return(TRUE)
  }
  FALSE
}

.vi_cfg_validate_union_elements <- function(value, spec, schema, path, report, allow_unknown) {
  kinds <- .vi_cfg_kinds_of(schema, spec)
  nodes <- .node_names_for(schema, spec)
  for (i in seq_along(value)) {
    element <- value[[i]]
    child <- paste0(path, "[", i - 1L, "]")
    if (is.null(element) || inherits(element, "vi_null")) next
    reason <- .vi_cfg_hostile(element)
    if (!is.null(reason)) {
      .vi_cfg_push(report, "invalid", list(path = child, reason = reason))
      next
    }
    reason <- .vi_cfg_nonfinite(element)
    if (!is.null(reason)) {
      .vi_cfg_push(report, "invalid", list(path = child, reason = reason))
      next
    }
    if (.vi_cfg_is_object(element)) {
      if (length(nodes)) .vi_cfg_validate_object(element, nodes, schema, child, report, allow_unknown)
      next
    }
    if ((is.atomic(element) || inherits(element, c("Date", "POSIXt", "difftime"))) && length(element) == 1L) {
      if (!.vi_cfg_kind_ok(.vi_cfg_atomic_kind(element), kinds, spec)) {
        .vi_cfg_push(report, "invalid", list(path = child, reason = "value does not match the option schema"))
      }
      next
    }
    .vi_cfg_push(report, "invalid", list(path = child, reason = "value does not match the option schema"))
  }
  invisible(NULL)
}

.vi_cfg_alternatives <- function(schema, spec) {
  found <- list()
  for (name in .node_names_for(schema, spec)) {
    node <- .vi_cfg_node(schema, name)
    if (is.null(node) || is.null(node$alternatives)) next
    for (alt in node$alternatives) found[[length(found) + 1L]] <- alt
  }
  found
}

.vi_cfg_scalar_reason <- function(value, kinds) {
  if (is.null(value) || inherits(value, "vi_null")) return(NULL)
  reason <- .vi_cfg_hostile(value)
  if (!is.null(reason)) return(reason)
  reason <- .vi_cfg_nonfinite(value)
  if (!is.null(reason)) return(reason)
  if (!(is.atomic(value) || inherits(value, c("JS_EVAL", "Date", "POSIXt", "difftime")))) {
    return("value does not match the option schema")
  }
  if (is.atomic(value) && length(value) != 1L) return("value does not match the option schema")
  if (!.vi_cfg_kind_ok(.vi_cfg_atomic_kind(value), kinds, list())) {
    return("value does not match the option schema")
  }
  NULL
}

# A JSON array is an unnamed list, or an atomic vector long enough that
# htmlwidgets does not unbox it. A length-one atomic stays a JSON scalar.
.vi_cfg_is_json_array <- function(value) {
  if (.vi_cfg_is_object(value)) return(FALSE)
  if (is.list(value)) return(TRUE)
  is.atomic(value) && !inherits(value, c("Date", "POSIXt", "difftime", "JS_EVAL")) && length(value) > 1L
}

.vi_cfg_array_reason <- function(value, kinds, scalar_atomic = FALSE) {
  if (is.null(value) || inherits(value, "vi_null")) return("value does not match the option schema")
  reason <- .vi_cfg_hostile(value)
  if (!is.null(reason)) return(reason)
  if (.vi_cfg_is_object(value)) return("value does not match the option schema")
  if (is.atomic(value) && !inherits(value, c("Date", "POSIXt", "difftime", "JS_EVAL"))) {
    if (length(value) == 1L && !isTRUE(scalar_atomic)) return("value does not match the option schema")
    if (length(value) == 0L) return(NULL)
    reason <- .vi_cfg_nonfinite(value)
    if (!is.null(reason)) return(reason)
    if (!.vi_cfg_kind_ok(.vi_cfg_atomic_kind(value), kinds, list())) {
      return("value does not match the option schema")
    }
    return(NULL)
  }
  if (!is.list(value)) return("value does not match the option schema")
  for (element in value) {
    reason <- .vi_cfg_scalar_reason(element, kinds)
    if (!is.null(reason)) return(reason)
  }
  NULL
}

.vi_cfg_dictionary_reason <- function(value, kinds) {
  if (is.list(value) && length(value) == 0L) return(NULL)
  if (!.vi_cfg_is_object(value)) return("value does not match the option schema")
  for (element in value) {
    reason <- .vi_cfg_scalar_reason(element, kinds)
    if (!is.null(reason)) return(reason)
  }
  NULL
}

.vi_cfg_object_keys_reason <- function(value, keys) {
  if (!.vi_cfg_is_object(value)) return("value does not match the option schema")
  if (is.null(keys)) return("value does not match the option schema")
  for (nm in names(value)) {
    spec <- keys[[nm]]
    if (is.null(spec)) return("value does not match the option schema")
    kinds <- .vi_cfg_chr(spec$kinds)
    element <- value[[nm]]
    if (isTRUE(spec$array)) {
      if (is.null(.vi_cfg_scalar_reason(element, kinds))) next
      reason <- .vi_cfg_array_reason(element, .vi_cfg_chr(spec$array_kinds), FALSE)
      if (!is.null(reason)) return(reason)
      next
    }
    reason <- .vi_cfg_scalar_reason(element, kinds)
    if (!is.null(reason)) return(reason)
  }
  NULL
}

.vi_cfg_element_reason <- function(value, element) {
  if (is.null(element)) return("value does not match the option schema")
  if (identical(element$container, "dictionary")) {
    return(.vi_cfg_dictionary_reason(value, .vi_cfg_chr(element$value_kinds)))
  }
  if (identical(element$container, "array")) {
    return(.vi_cfg_array_reason(value, .vi_cfg_chr(element$kinds), element$scalar_atomic))
  }
  if (.vi_cfg_is_object(value)) return(.vi_cfg_object_keys_reason(value, element$object_keys))
  scalar <- .vi_cfg_scalar_reason(value, .vi_cfg_chr(element$kinds))
  if (is.null(scalar)) return(NULL)
  if (isTRUE(element$array)) {
    array_reason <- .vi_cfg_array_reason(value, .vi_cfg_chr(element$array_kinds), FALSE)
    if (is.null(array_reason)) return(NULL)
  }
  scalar
}

.vi_cfg_alternative_reason <- function(value, alt) {
  if (identical(alt$container, "list")) {
    if (.vi_cfg_is_object(value) || !is.list(value)) return("value does not match the option schema")
    for (element in value) {
      if (is.null(element) || inherits(element, "vi_null")) next
      reason <- .vi_cfg_element_reason(element, alt$element)
      if (!is.null(reason)) return(reason)
    }
    return(NULL)
  }
  if (identical(alt$container, "dictionary")) {
    if (!.vi_cfg_is_object(value)) return("value does not match the option schema")
    for (element in value) {
      if (is.null(element) || inherits(element, "vi_null")) next
      reason <- .vi_cfg_element_reason(element, alt$value)
      if (!is.null(reason)) return(reason)
    }
    return(NULL)
  }
  if (identical(alt$container, "array")) {
    if (!.vi_cfg_is_json_array(value)) return("value does not match the option schema")
    if (is.null(alt$element)) return(.vi_cfg_array_reason(value, .vi_cfg_chr(alt$kinds), FALSE))
    if (is.atomic(value) && !inherits(value, c("Date", "POSIXt", "difftime", "JS_EVAL"))) {
      return(.vi_cfg_array_reason(value, .vi_cfg_chr(alt$element$kinds), FALSE))
    }
    for (element in value) {
      if (is.null(element) || inherits(element, "vi_null")) next
      reason <- .vi_cfg_element_reason(element, alt$element)
      if (!is.null(reason)) return(reason)
    }
    return(NULL)
  }
  "value does not match the option schema"
}

.vi_cfg_validate_alternatives <- function(value, alts, path, report) {
  reasons <- character()
  for (alt in alts) {
    reason <- .vi_cfg_alternative_reason(value, alt)
    if (is.null(reason)) return(invisible(NULL))
    reasons <- c(reasons, reason)
  }
  reason <- "value does not match the option schema"
  if ("non-finite numbers are refused" %in% reasons) reason <- "non-finite numbers are refused"
  hostile <- reasons[grepl("tabular values|factors are|integer64|matrices and arrays|cannot be an ECharts", reasons)]
  if (length(hostile)) reason <- hostile[[1L]]
  .vi_cfg_push(report, "invalid", list(path = path, reason = reason))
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
  native_value<-any(vapply(spec$accepted_shapes,function(shape)identical(shape$kind,'native_value'),logical(1)))
  if ((isTRUE(spec$any) || native_value) && !length(.node_names_for(schema, spec))) {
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
  alts <- .vi_cfg_alternatives(schema, spec)
  if (length(alts)) {
    .vi_cfg_validate_alternatives(value, alts, path, report)
    return(invisible(NULL))
  }
  # Reuse the replacement API's resolved native shape authority. The old
  # flat flags cannot represent recovered scalar/object/tuple array unions.
  # Existing hostile/nonfinite and series-family guards remain above this.
  shapes<-spec$accepted_shapes
  arrays<-length(shapes)&&any(vapply(shapes,function(a)'array'%in%names(a)||'tuple'%in%names(a),logical(1)))
  if(arrays&&!isTRUE(spec$component_array)) {
    candidate<-value
    only_array<-all(vapply(shapes,function(a)'array'%in%names(a)||'tuple'%in%names(a),logical(1)))
    if(only_array&&is.atomic(candidate)&&length(candidate)==1L&&!inherits(candidate,'JS_EVAL'))candidate<-as.list(candidate)
    if(!.pe_shape_matches(candidate,shapes,missing=key%in%c('data','source','coord','value'),allow_unknown=allow_unknown)) {
      # Report field names, never observation values, for rejected nested input.
      fields<-names(candidate)
      if(is.list(candidate))for(item in head(candidate,8L))if(is.list(item))fields<-union(fields,names(item))
      detail<-if(length(fields))paste0('; fields: ',paste(head(fields,12L),collapse=', ')) else ''
      reason<-.vi_cfg_nonfinite(value)
      if(is.null(reason))reason<-paste0('value does not match the option schema (native array/tuple/union',detail,')')
      .vi_cfg_push(report,'invalid',list(path=path,reason=reason))
    }
    return(invisible(NULL))
  }
  kinds <- .vi_cfg_kinds_of(schema, spec)
  if (is.atomic(value) || inherits(value, c("JS_EVAL", "Date", "POSIXt", "difftime"))) {
    if (.vi_cfg_nested_only(schema, spec)) {
      .vi_cfg_push(report, "invalid", list(path = path, reason = "value does not match the option schema"))
      return(invisible(NULL))
    }
    kind <- .vi_cfg_atomic_kind(value)
    if (!inherits(value, "JS_EVAL") && is.atomic(value) && length(value) > 1L && !.vi_cfg_may_array(schema, spec)) {
      .vi_cfg_push(report, "invalid", list(path = path, reason = "expected a single value"))
      return(invisible(NULL))
    }
    if (!inherits(value, "JS_EVAL") && is.atomic(value) && length(value) > 1L &&
        .vi_cfg_may_array(schema, spec) && !.vi_cfg_flat_primitive_array(schema, spec) &&
        !.vi_cfg_nested(schema, spec)) {
      .vi_cfg_push(report, "invalid", list(path = path, reason = "expected a single value"))
      return(invisible(NULL))
    }
    use_kinds <- kinds
    if (!inherits(value, "JS_EVAL") && is.atomic(value) && length(value) > 1L) {
      element_kinds <- .vi_cfg_array_kinds(schema, spec)
      if (!is.null(element_kinds)) use_kinds <- element_kinds
    }
    if (!.vi_cfg_kind_ok(kind, use_kinds, spec)) {
      .vi_cfg_push(report, "invalid", list(path = path, reason = "value does not match the option schema"))
    }
    return(invisible(NULL))
  }
  nodes <- .node_names_for(schema, spec)
  if (.vi_cfg_is_object(value)) {
    # number[][] and ZRColor[][] are not option objects. A union that also
    # names an object, such as a gradient color, still uses that alternative.
    if (.vi_cfg_nested(schema, spec) && !.vi_cfg_object_alternative(schema, spec) &&
        !.vi_cfg_schema_gap(schema, spec)) {
      .vi_cfg_push(report, "invalid", list(path = path, reason = "value does not match the option schema"))
      return(invisible(NULL))
    }
    if (.vi_cfg_object_alternative(schema, spec)) {
      .vi_cfg_validate_object(value, nodes, schema, path, report, allow_unknown)
      return(invisible(NULL))
    }
    # Known numeric and other primitive fields reject an object even when
    # allow_unknown keeps unrecognized paths. A missing declaration stays open.
    if (!.vi_cfg_schema_gap(schema, spec) && length(kinds)) {
      .vi_cfg_push(report, "invalid", list(path = path, reason = "value does not match the option schema"))
    }
    return(invisible(NULL))
  }
  if (is.list(value)) {
    if (!.vi_cfg_may_array(schema, spec) && !isTRUE(spec$any)) {
      .vi_cfg_push(report, "invalid", list(path = path, reason = "expected an option object"))
      return(invisible(NULL))
    }
    # A nested array is a list of rows. A list of color objects is ZRColor[],
    # which is a different rank, so it is not validated as an object array.
    if (.vi_cfg_nested(schema, spec)) {
      .vi_cfg_validate_nested_list(value, spec, schema, path, report, allow_unknown)
      return(invisible(NULL))
    }
    if (isTRUE(spec$array) && .vi_cfg_primitive_object_array(schema, spec)) {
      .vi_cfg_validate_union_elements(value, spec, schema, path, report, allow_unknown)
      return(invisible(NULL))
    }
    if (isTRUE(spec$component_array) || (.vi_cfg_object_alternative(schema, spec) && length(value) && all(vapply(value, .vi_cfg_is_object, logical(1))))) {
      for (i in seq_along(value)) {
        child <- paste0(path, "[", i - 1L, "]")
        if (.vi_cfg_is_object(value[[i]]) && length(nodes)) {
          .vi_cfg_validate_object(value[[i]], nodes, schema, child, report, allow_unknown)
        }
      }
      return(invisible(NULL))
    }
    if (!.vi_cfg_flat_primitive_array(schema, spec) && .vi_cfg_object_alternative(schema, spec) &&
        !.vi_cfg_schema_gap(schema, spec)) {
      for (i in seq_along(value)) {
        child <- paste0(path, "[", i - 1L, "]")
        element <- value[[i]]
        if (is.null(element) || inherits(element, "vi_null")) next
        if (!.vi_cfg_is_object(element)) {
          .vi_cfg_push(report, "invalid", list(path = child, reason = "expected an option object"))
          next
        }
        if (length(nodes)) .vi_cfg_validate_object(element, nodes, schema, child, report, allow_unknown)
      }
      return(invisible(NULL))
    }
    if (!.vi_cfg_object_alternative(schema, spec) && !.vi_cfg_schema_gap(schema, spec) && length(kinds)) {
      element_kinds <- .vi_cfg_array_kinds(schema, spec)
      use_kinds <- if (is.null(element_kinds)) kinds else element_kinds
      for (i in seq_along(value)) {
        el <- value[[i]]
        child <- paste0(path, "[", i - 1L, "]")
        if (is.null(el) || inherits(el, "vi_null")) next
        reason <- .vi_cfg_nonfinite(el)
        if (!is.null(reason)) {
          .vi_cfg_push(report, "invalid", list(path = child, reason = reason))
          next
        }
        if (.vi_cfg_is_object(el) || (is.list(el) && !.vi_cfg_is_atomic_list(el))) {
          .vi_cfg_push(report, "invalid", list(path = child, reason = "value does not match the option schema"))
          next
        }
        if (is.atomic(el) && length(el) > 1L) {
          .vi_cfg_push(report, "invalid", list(path = child, reason = "expected a single value"))
          next
        }
        if (!.vi_cfg_kind_ok(.vi_cfg_atomic_kind(el), use_kinds, spec)) {
          .vi_cfg_push(report, "invalid", list(path = child, reason = "value does not match the option schema"))
        }
      }
    }
  }
  invisible(NULL)
}

.vi_cfg_validate_unchecked <- function(value, schema, path, report, allow_unknown) {
  # OHLC and other supplied tuple grids are data. A finite grid matches `any`.
  # Non-finite cells stay on the slow path so the reported cell path is exact.
  if (.vi_cfg_is_tuple_grid(value) || .vi_cfg_is_scalar_array(value)) {
    raw <- unlist(value, use.names = FALSE)
    if (!(is.numeric(raw) && any(is.infinite(raw) | is.nan(raw)))) return(invisible(NULL))
  }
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
#'   reported and kept. When FALSE, those keys are invalid. Known fields use
#'   their declared type under either policy.
#' @param on_invalid \code{"refuse"} stops. \code{"report"} returns the findings.
#' @return A \code{vi_config_report}. The option is not modified.
vi_config_validate <- function(option, allow_unknown = FALSE, on_invalid = c("refuse", "report")) {
  on_invalid <- match.arg(on_invalid)
  if (!is.logical(allow_unknown) || length(allow_unknown) != 1L || is.na(allow_unknown)) {
    stop("CONFIG_SCHEMA: allow_unknown must be TRUE or FALSE.", call. = FALSE)
  }
  report <- .vi_cfg_report_new()
  .vi_cfg_validate_root(option, .vi_cfg_validation_schema(), report, allow_unknown)
  out <- .vi_cfg_report_list(report)
  if (identical(on_invalid, "refuse") && length(out$invalid)) {
    stop(paste0("CONFIG_INVALID: ", paste(vapply(out$invalid, function(item) {
      paste(item$path, item$reason)
    }, character(1)), collapse = "; ")), call. = FALSE)
  }
  structure(out, class = c("vi_config_report", "list"))
}
