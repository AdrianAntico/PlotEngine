# Configuration basis 1.0.0.
# Ordinary construction validates the parameters the caller supplied by joining
# atomic family and common tables. Trusted defaults, themes, and generated
# presentation are applied by a structural merge. Scientific arrays stay leaves.
# vi_resolve_config() remains the on-demand schema diagnostic.

.vi_basis_version <- "1.0.0"

.vi_basis_root <- function() {
  path <- system.file("config", "basis", .vi_basis_version, package = "PlotEngine")
  if (!nzchar(path)) {
    dev <- Sys.getenv("VI_SOURCE_ROOT", unset = "")
    if (nzchar(dev)) path <- file.path(dev, "inst", "config", "basis", .vi_basis_version)
  }
  if (!nzchar(path) || !dir.exists(path)) {
    stop("CONFIG_BASIS: the configuration basis is not installed.", call. = FALSE)
  }
  path
}

.vi_basis_read <- function(path) {
  data.table::fread(path, colClasses = "character", na.strings = NULL, showProgress = FALSE, data.table = TRUE)
}

.vi_basis_load <- function() {
  cached <- .vi_cfg_env$basis
  if (is.list(cached) && identical(cached$version, .vi_basis_version)) return(cached)
  basis <- .pe_compiled_basis
  if (!identical(basis$version, .vi_basis_version)) {
    basis <- .vi_basis_build(.vi_basis_root())
  }
  .vi_cfg_env$basis <- basis
  basis
}

.vi_basis_build <- function(root) {
  files <- sort(list.files(root, pattern = "^parameters\\.csv$", recursive = TRUE, full.names = TRUE))
  if (!length(files)) stop("CONFIG_BASIS: parameter tables are missing.", call. = FALSE)
  parts <- lapply(files, function(file) {
    table <- .vi_basis_read(file)
    table[, family := basename(dirname(file))]
    table
  })
  parameters <- data.table::rbindlist(parts, use.names = TRUE, fill = TRUE)
  types <- .vi_basis_read(file.path(root, "types.csv"))
  allowed <- .vi_basis_read(file.path(root, "allowed_values.csv"))
  constraints <- .vi_basis_read(file.path(root, "constraints.csv"))
  applicability <- .vi_basis_read(file.path(root, "applicability.csv"))
  release <- .vi_basis_read(file.path(root, "release.csv"))
  flags <- types[, .(
    accepts_any = any(accepted_type == "any"),
    accepts_object = any(accepted_type == "object"),
    accepts_array = any(accepted_type == "array"),
    accepts_string = any(accepted_type == "string"),
    accepts_number = any(accepted_type == "number"),
    accepts_boolean = any(accepted_type == "boolean"),
    accepts_function = any(accepted_type == "function")
  ), by = parameter_id]
  native <- parameters[default_source == "native"]
  native <- native[!duplicated(property_path)]
  data.table::setkey(native, property_path)
  data.table::setkey(parameters, parameter_id)
  data.table::setkey(flags, parameter_id)
  cached <- list(
    version = .vi_basis_version,
    release = release,
    parameters = parameters,
    types = types,
    allowed = allowed,
    constraints = constraints,
    applicability = applicability,
    flags = flags,
    native = native
  )
  cached
}

.vi_validation_basis <- function(basis) {
  columns <- c("property_path", "parameter_id", "family", "accepted_type", "minimum", "maximum", "allowed_rule_id")
  rules <- basis$flags[basis$native[, ..columns], on = "parameter_id"]
  data.table::setkey(rules, property_path)
  paths <- rules$property_path
  duplicate_paths <- anyDuplicated(paths) > 0L
  # Keys and constraints belong to the installed registry. Index them once
  # while building the validation basis, before a chart supplies any options.
  ids <- c(basis$constraints$left_parameter_id, basis$constraints$right_parameter_id)
  coupled <- unique(sub("[.].*$", "", paths[rules$parameter_id %in% ids]))
  list(version = basis$version, rules = rules, allowed = basis$allowed,
       constraints = basis$constraints, duplicate_paths = duplicate_paths,
       coupled = coupled)
}

.vi_basis_family_ids <- function(basis, family) {
  if (is.null(family) || !nzchar(family)) return(basis$parameters$parameter_id)
  requested <- family
  extra <- basis$applicability[family == requested]$parameter_id
  basis$parameters[family %in% c("common", "vi", requested) | parameter_id %in% extra]$parameter_id
}

#' Scientific representation limits.
#'
#' Three layers stay separate: the authoritative prepared value, the value
#' transmitted to the renderer, and display text. The table is the shared
#' basis file \code{representation.csv}.
#' @return A data frame with topic, layer, language, and policy.
vi_representation_policy <- function() {
  path <- system.file("config", "basis", "1.0.0", "representation.csv", package = "PlotEngine")
  if (!nzchar(path)) stop("CONFIG_BASIS: the representation policy is not installed.", call. = FALSE)
  data.table::setDF(data.table::fread(path, colClasses = "character"))
}

#' Ownership of the data checks VI still applies.
#'
#' Upstream estimation is not in this table. Removed checks are listed so a
#' caller can see that VI no longer owns them.
#' @return A data frame with check_id, class, action, where, and note.
vi_data_checks <- function() {
  path <- system.file("config", "basis", "1.0.0", "data_checks.csv", package = "PlotEngine")
  if (!nzchar(path)) stop("CONFIG_BASIS: the data-check table is not installed.", call. = FALSE)
  data.table::setDF(data.table::fread(path, colClasses = "character"))
}

#' List configuration parameters.
#'
#' The result is a read-only copy of the atomic basis. \code{family} keeps the
#' common table, the shared VI arguments, that family's table, and parameters
#' explicitly applicable to the family.
#' @param family Optional chart family such as \code{"candles"} or \code{"lines"}.
#' @return A data frame. Cells are atomic. Scientific observations are not rows.
vi_config_parameters <- function(family = NULL) {
  if (!is.null(family) && (!is.character(family) || length(family) != 1L || is.na(family) || !nzchar(family))) {
    stop("CONFIG_BASIS: family must be one chart family name.", call. = FALSE)
  }
  basis <- .vi_basis_load()
  if (is.null(family)) {
    out <- data.table::copy(basis$parameters)
  } else {
    requested <- family
    extra <- basis$applicability[family == requested]$parameter_id
    out <- data.table::copy(basis$parameters[family %in% c("common", "vi", requested) | parameter_id %in% extra])
  }
  data.table::setorderv(out, c("family", "property_path"))
  data.table::setDF(out)
  out
}

#' Describe one configuration parameter.
#'
#' @param id Parameter id such as \code{"common:title.text"} or \code{"vi:zoom"}.
#' @return A list with the parameter, accepted types, allowed values, constraints,
#'   description, example, and diagnostic guidance.
vi_config_parameter <- function(id) {
  if (!is.character(id) || length(id) != 1L || is.na(id) || !nzchar(id)) {
    stop("CONFIG_BASIS: id must be one parameter id.", call. = FALSE)
  }
  basis <- .vi_basis_load()
  row <- basis$parameters[parameter_id == id]
  if (!nrow(row)) stop("CONFIG_BASIS: unknown parameter.", call. = FALSE)
  record <- as.list(row[1L])
  record$accepted_types <- basis$types[parameter_id == id]$accepted_type
  rule <- record$allowed_rule_id
  record$allowed_values <- if (nzchar(rule)) basis$allowed[parameter_id == rule]$value else character()
  related <- basis$constraints[left_parameter_id == id | right_parameter_id == id]
  record$constraints <- if (nrow(related)) data.table::setDF(data.table::copy(related)) else NULL
  record
}

.vi_basis_option_of <- function(chart) {
  if (inherits(chart, "vi_visualization")) return(vi_plot_option(chart))
  if (inherits(chart, "vi_chart") && is.list(chart$option)) return(chart$option)
  stop("CONFIG_BASIS: inspect a vi_visualization or vi_chart.", call. = FALSE)
}

.vi_basis_at <- function(option, path) {
  if (!nzchar(path)) return(option)
  steps <- .vi_cfg_parse_path(path)
  node <- option
  for (step in steps) {
    if (!is.list(node)) return(NULL)
    node <- node[[step$key]]
    if (is.null(node)) return(NULL)
    if (!is.na(step$index)) {
      elements <- if (.vi_cfg_is_object(node)) list(node) else node
      at <- step$index + 1L
      if (at < 1L || at > length(elements)) return(NULL)
      node <- elements[[at]]
    }
  }
  node
}

.vi_basis_summarize <- function(value) {
  if (is.null(value)) return("null")
  if (inherits(value, "JS_EVAL")) return("function")
  if (.vi_cfg_is_tuple_grid(value) || .vi_cfg_is_scalar_array(value)) {
    return(paste0("array(", length(value), ")"))
  }
  if (is.atomic(value) && length(value) > 8L) return(paste0(typeof(value), "[", length(value), "]"))
  if (.vi_cfg_is_object(value)) return(paste0("object(", paste(names(value), collapse = ", "), ")"))
  if (is.list(value)) return(paste0("array(", length(value), ")"))
  paste(as.character(value), collapse = ", ")
}

#' Inspect resolved configuration for an existing chart.
#'
#' Scalar presentation values are returned as stored. Scientific arrays are
#' described by length so inspection does not copy the observations.
#' @param chart A vi_visualization or vi_chart.
#' @param path Optional ECharts path such as \code{"title.text"} or \code{"yAxis.min"}.
#'   NULL lists the resolved root fields.
#' @return A data frame of resolved fields, or one row when \code{path} is set.
vi_config_inspect <- function(chart, path = NULL) {
  option <- .vi_basis_option_of(chart)
  basis <- .vi_basis_load()
  family <- if (is.list(chart$specification)) chart$specification$family else NULL
  if (!is.null(path)) {
    if (!is.character(path) || length(path) != 1L || is.na(path) || !nzchar(path)) {
      stop("CONFIG_BASIS: path must be one option path.", call. = FALSE)
    }
    .vi_cfg_parse_path(path)
    property <- gsub("\\[[0-9]+\\]", "", path, perl = TRUE)
    known <- basis$native[property_path == property]
    value <- .vi_basis_at(option, path)
    out <- data.frame(
      path = path,
      property_path = property,
      parameter_id = if (nrow(known)) known$parameter_id[[1L]] else NA_character_,
      family = if (!is.null(family)) as.character(family)[[1L]] else NA_character_,
      resolved = .vi_basis_summarize(value),
      description = if (nrow(known)) known$description[[1L]] else NA_character_,
      stringsAsFactors = FALSE
    )
    return(out)
  }
  keys <- names(option)
  if (!length(keys)) {
    return(data.frame(path = character(), resolved = character(), parameter_id = character(), stringsAsFactors = FALSE))
  }
  rows <- lapply(keys, function(key) {
    known <- basis$native[property_path == key]
    data.frame(
      path = key,
      property_path = key,
      parameter_id = if (nrow(known)) known$parameter_id[[1L]] else NA_character_,
      family = if (!is.null(family)) as.character(family)[[1L]] else NA_character_,
      resolved = .vi_basis_summarize(option[[key]]),
      description = if (nrow(known)) known$description[[1L]] else NA_character_,
      stringsAsFactors = FALSE
    )
  })
  do.call(rbind, rows)
}

.vi_basis_finite <- function(value) {
  raw <- value
  if (.vi_cfg_is_tuple_grid(value) || .vi_cfg_is_scalar_array(value)) raw <- unlist(value, use.names = FALSE)
  if (!is.numeric(raw)) return(NA)
  !any(is.infinite(raw) | is.nan(raw))
}

# series.data and dataset.source are scientific values, not parameter cells.
.vi_basis_data_leaf <- function(path) {
  if (!is.character(path) || length(path) != 1L || !nzchar(path)) return(FALSE)
  if (!endsWith(path, "data") && !endsWith(path, "source") && !endsWith(path, "]")) return(FALSE)
  property <- gsub("\\[[0-9]+\\]", "", path, perl = TRUE)
  property %in% c("series.data", "dataset.source")
}

.vi_basis_kind <- function(value) {
  if (inherits(value, "JS_EVAL")) return("function")
  if (inherits(value, c("Date", "POSIXt", "difftime"))) return("string")
  if (is.character(value)) return("string")
  if (is.numeric(value)) return("number")
  if (is.logical(value)) return("boolean")
  NA_character_
}

.vi_basis_member_kinds <- function(value) {
  kinds <- character()
  for (el in value) {
    if (is.null(el)) next
    kind <- .vi_basis_kind(el)
    if (is.na(kind) || !nzchar(kind)) kind <- "object"
    if (!kind %in% kinds) kinds <- c(kinds, kind)
  }
  paste(kinds, collapse = "|")
}

.vi_basis_members_ok <- function(member_kinds, accepts_string, accepts_number, accepts_boolean, accepts_function, accepts_object) {
  ok <- rep(TRUE, length(member_kinds))
  hit <- !is.na(member_kinds) & nzchar(member_kinds)
  if (!any(hit)) return(ok)
  for (i in which(hit)) {
    parts <- strsplit(member_kinds[[i]], "|", fixed = TRUE)[[1L]]
    flags <- c(
      string = isTRUE(accepts_string[[i]]),
      number = isTRUE(accepts_number[[i]]),
      boolean = isTRUE(accepts_boolean[[i]]),
      object = isTRUE(accepts_object[[i]])
    )
    flags[["function"]] <- isTRUE(accepts_function[[i]])
    ok[[i]] <- all(vapply(parts, function(part) isTRUE(flags[[part]]), logical(1)))
  }
  ok
}

.vi_basis_push <- function(rows, path, value_type, element_type, value_length, value_text, value_number, finite, hostile, member_kinds = "") {
  rows[[length(rows) + 1L]] <- list(
    path = path,
    value_type = value_type,
    element_type = element_type,
    value_length = value_length,
    value_text = value_text,
    value_number = value_number,
    finite = finite,
    hostile = if (is.null(hostile)) "" else hostile,
    member_kinds = if (is.null(member_kinds)) "" else member_kinds
  )
  rows
}

# Classify this node only. Flatten visits children, so a recursive hostile
# search here would walk every descendant once per ancestor.
.vi_basis_hostile_here <- function(value) {
  if (is.null(value) || inherits(value, c("JS_EVAL", "vi_null", "vi_clear", "vi_replace", "Date", "POSIXt", "difftime"))) {
    return(NULL)
  }
  if (is.data.frame(value)) return("tabular values are not ECharts options")
  if (is.factor(value)) return("factors are not ECharts values")
  if (inherits(value, "integer64")) return("integer64 is not an ECharts value")
  if (!is.null(dim(value))) return("matrices and arrays are not flattened into options")
  if (is.function(value) || is.language(value) || is.environment(value) || is.raw(value) || is.complex(value)) {
    return("this R value cannot be an ECharts option")
  }
  NULL
}

.vi_basis_flatten <- function(value, path, rows) {
  # Most native style leaves are ordinary scalar properties. Classify those
  # before testing tuple grids, component arrays or special R object classes.
  if (is.null(attributes(value)) && length(value)==1L && !.vi_basis_data_leaf(path)) {
    kind <- switch(typeof(value), character="string", integer="number", double="number", logical="boolean", NULL)
    if (!is.null(kind)) {
      numeric <- identical(kind,"number")
      return(.vi_basis_push(rows,path,kind,kind,1L,as.character(value),
                            if (numeric) as.numeric(value) else NA_real_,
                            if (numeric) !is.infinite(value) && !is.nan(value) else NA,""))
    }
  }
  if (inherits(value, c("vi_clear", "vi_null")) || is.null(value)) {
    return(.vi_basis_push(rows, path, "sentinel", "", 0L, "", NA_real_, NA, ""))
  }
  if (inherits(value, "vi_replace")) return(.vi_basis_flatten(value$value, path, rows))
  hostile <- .vi_basis_hostile_here(value)
  if (!is.null(hostile)) {
    return(.vi_basis_push(rows, path, "hostile", "", 0L, "", NA_real_, NA, hostile))
  }
  if (.vi_basis_data_leaf(path)) {
    kind <- if (is.list(value) || (is.atomic(value) && length(value) != 1L)) "array" else .vi_basis_kind(value)
    if (is.na(kind)) kind <- "array"
    return(.vi_basis_push(rows, path, kind, "any", length(value), paste0("array(", length(value), ")"), NA_real_, NA, ""))
  }
  if (.vi_cfg_is_tuple_grid(value)) {
    sample <- unlist(value, use.names = FALSE)
    element <- .vi_basis_kind(sample)
    if (is.na(element)) element <- "object"
    return(.vi_basis_push(rows, path, "array", element, length(value), paste0("array(", length(value), ")"), NA_real_, .vi_basis_finite(value), ""))
  }
  if (.vi_cfg_is_scalar_array(value)) {
    sample <- value[[1L]]
    element <- .vi_basis_kind(sample)
    if (is.na(element)) element <- "object"
    # Each list member keeps its own kind. unlist() would coerce a number beside a string.
    return(.vi_basis_push(
      rows, path, "array", element, length(value), paste0("array(", length(value), ")"),
      NA_real_, .vi_basis_finite(value), "", .vi_basis_member_kinds(value)
    ))
  }
  if (.vi_cfg_is_object(value)) {
    rows <- .vi_basis_push(rows, path, "object", "", length(value), "object", NA_real_, NA, "")
    keys <- names(value)
    paths <- if (nzchar(path)) paste0(path, ".", keys) else keys
    # Each subtree owns its rows. Passing the accumulated prefix through
    # every recursive append copies earlier siblings again at each leaf.
    children <- lapply(seq_along(keys), function(i)
      .vi_basis_flatten(value[[keys[[i]]]], paths[[i]], list()))
    return(c(rows, unlist(children, recursive=FALSE, use.names=FALSE)))
  }
  if (is.list(value)) {
    objects <- length(value) && all(vapply(value, function(el) {
      is.null(el) || .vi_cfg_is_object(el) || inherits(el, c("vi_clear", "vi_null", "vi_replace"))
    }, logical(1)))
    if (objects) {
      rows <- .vi_basis_push(rows, path, "array", "object", length(value), paste0("array(", length(value), ")"), NA_real_, NA, "")
      paths <- paste0(path, "[", seq_along(value) - 1L, "]")
      children <- lapply(seq_along(value), function(i)
        .vi_basis_flatten(value[[i]], paths[[i]], list()))
      return(c(rows, unlist(children, recursive=FALSE, use.names=FALSE)))
    }
    kind <- if (length(value)) .vi_basis_kind(value[[1L]]) else ""
    return(.vi_basis_push(rows, path, "array", if (is.na(kind)) "object" else kind, length(value), paste0("array(", length(value), ")"), NA_real_, .vi_basis_finite(value), ""))
  }
  kind <- .vi_basis_kind(value)
  if (is.na(kind)) {
    return(.vi_basis_push(rows, path, "hostile", "", length(value), "", NA_real_, NA, "this R value cannot be an ECharts option"))
  }
  text <- if (length(value) == 1L) as.character(value) else paste0(kind, "[", length(value), "]")
  number <- if (identical(kind, "number") && length(value) == 1L) as.numeric(value) else NA_real_
  .vi_basis_push(rows, path, kind, kind, length(value), text, number, .vi_basis_finite(value), "")
}

.vi_publication_field_rows <- function(value, path, cache) {
  # Retain small value-semantic fields only. Validate the final combination
  # against the current basis even when a field's classification is reused.
  if (utils::object.size(value) > 32768 || !.vi_plain_option(value))
    return(.vi_basis_flatten(value, path, list()))
  key <- serialize(list(path,value), NULL, version=3L)
  id <- digest::digest(key,algo="xxhash64",serialize=FALSE)
  entry <- cache$fields[[id]]
  if (!is.null(entry) && identical(key,entry$key)) return(entry$rows)
  rows <- .vi_basis_flatten(value,path,list())
  size <- length(key) + as.numeric(utils::object.size(rows))
  if (size <= 262144 && cache$field_bytes + size <= 2097152) {
    cache$fields[[id]] <- list(key=key,rows=rows)
    cache$field_bytes <- cache$field_bytes + size
  }
  rows
}

.vi_empty_findings <- function() data.frame(
    path = character(), supplied_type = character(), supplied_value = character(),
    expected = character(), family = character(), status = character(), reason = character(),
    suggestion = character(), parameter_id = character(), stringsAsFactors = FALSE
  )

# An ordinary option object with unchanged keys has the same object rule.
# Visit its changed children. Unchanged opaque data, array members and native
# properties keep their original validation path. All other shapes use the
# canonical classifier, including callback and sentinel handling.
.vi_changed_field_rows <- function(old, value, path, rows) {
  if (identical(old,value,num.eq=FALSE,single.NA=FALSE,attrib.as.set=FALSE)) return(rows)
  if (typeof(old)=="list" && typeof(value)=="list" && !is.object(old) && !is.object(value) &&
      length(old)==length(value) && identical(attributes(old),attributes(value)) &&
      all(names(attributes(value)) %in% "names") && !.vi_basis_data_leaf(path)) {
    keys <- names(value)
    if (!is.null(keys) && all(nzchar(keys)) && !anyNA(keys) && !anyDuplicated(keys)) {
      for (key in keys)
        rows <- .vi_changed_field_rows(old[[key]],value[[key]],paste0(path,".",key),rows)
      return(rows)
    }
    # A list consisting entirely of named objects is a component array on
    # both sides; its length and its zero-based index paths are unchanged.
    component <- function(x) typeof(x)=="list" && !is.object(x) && length(x)>0L && .vi_cfg_is_object(x)
    if (is.null(keys) && length(value) && all(vapply(old,component,logical(1))) &&
        all(vapply(value,component,logical(1)))) {
      for (i in seq_along(value))
        rows <- .vi_changed_field_rows(old[[i]],value[[i]],paste0(path,"[",i-1L,"]"),rows)
      return(rows)
    }
  }
  .vi_basis_flatten(value,path,rows)
}

# Only an exact, previously accepted, value-semantic field may skip the
# diagnostic pass. Keep all fields participating in cross-field rules together.
.vi_checked_fields <- function(option, basis, cache) {
  keys <- names(option)
  if (anyNA(keys) || anyDuplicated(keys) || any(!grepl("^[A-Za-z][A-Za-z0-9_]*$", keys)))
    return(.vi_diagnose_fields(option, basis, TRUE, cache))
  if (is.null(cache$accepted)) {
    cache$accepted <- new.env(hash=TRUE,parent=emptyenv())
    cache$accepted_bytes <- 0
    cache$coupled <- basis$coupled
  }
  independent <- setdiff(keys,cache$coupled)
  previous <- function(key) {
    snapshots <- cache$accepted[[key]]
    for (value in snapshots)
      if (identical(value,option[[key]],num.eq=FALSE,single.NA=FALSE,attrib.as.set=FALSE))
        return(TRUE)
    FALSE
  }
  hits <- independent[vapply(independent,previous,logical(1))]
  pending <- option[!keys %in% hits]
  if (!length(pending)) return(.vi_empty_findings())
  rows <- list()
  compared <- FALSE
  for (key in names(pending)) {
    values <- cache$accepted[[key]]
    if (length(values)) {
      compared <- TRUE
      rows <- .vi_changed_field_rows(values[[length(values)]],pending[[key]],key,rows)
    } else {
      rows <- .vi_basis_flatten(pending[[key]],key,rows)
    }
  }
  findings <- .vi_diagnose_rows(rows,basis,TRUE)
  if (nrow(findings)) {
    if (length(hits) || compared) return(.vi_diagnose_fields(option,basis,TRUE,cache))
    return(findings)
  }
  for (key in setdiff(independent,hits)) {
    values <- cache$accepted[[key]]
    if (length(values)>=4L || cache$accepted_bytes>=2097152) next
    value <- option[[key]]
    size <- as.numeric(utils::object.size(value))+128
    if (size>131072 || cache$accepted_bytes+size>2097152 || !.vi_plain_option(value)) next
    cache$accepted[[key]] <- c(values,list(data.table::copy(value)))
    cache$accepted_bytes <- cache$accepted_bytes+size
  }
  findings
}

#' Diagnose explicit configuration without building a chart.
#'
#' Only the supplied option is checked. The check joins those paths to the
#' basis and does not walk trusted defaults. \code{series.data} and
#' \code{dataset.source} are one opaque leaf each: cells are not schema
#' rules, and a finite-number rule is not applied to them. Configuration
#' scalars and configuration arrays still refuse non-finite numbers.
#' A flat array is valid when every member kind is an accepted non-array
#' type. An empty array stays valid. Nested arrays stay one row.
#' A path absent from the registry is \code{unverified}. It is passed through
#' and is not invalid. \code{allow_unknown} is retained for callers and does
#' not reject a native omission. Strict schema refusal of unknown keys remains
#' \code{vi_config_validate(allow_unknown = FALSE)}.
#' @param option A named native option list, or NULL.
#' @param allow_unknown Retained for callers. A native omission stays unverified
#'   in either mode. Known paths still use their declared type.
#' @return A data frame. Invalid rows have a reason. Unverified rows name the
#'   path and leave the reason empty. An empty frame means every supplied path
#'   is a known valid value.
vi_config_diagnose <- function(option = list(), allow_unknown = TRUE) {
  .vi_config_diagnose(option, allow_unknown, invalid_only = FALSE)
}

.vi_config_diagnose <- function(option, allow_unknown, invalid_only) {
  if (!is.logical(allow_unknown) || length(allow_unknown) != 1L || is.na(allow_unknown)) {
    stop("CONFIG_BASIS: allow_unknown must be TRUE or FALSE.", call. = FALSE)
  }
  if (is.null(option)) option <- list()
  if (!.vi_cfg_is_object(option) && !(is.list(option) && !length(option))) {
    stop("CONFIG_BASIS: option must be a named list.", call. = FALSE)
  }
  basis <- .pe_validation_basis
  if (!identical(basis$version, .vi_basis_version)) basis <- .vi_validation_basis(.vi_basis_load())
  cache <- .vi_cfg_env$publication_cache
  if (invalid_only && length(option) && !is.null(cache) &&
      identical(basis$version,.vi_basis_version) && !isTRUE(.vi_cfg_env$basis_oracle))
    return(.vi_checked_fields(option,basis,cache))
  .vi_diagnose_fields(option,basis,invalid_only,cache)
}

.vi_diagnose_fields <- function(option,basis,invalid_only,cache) {
  rows <- list()
  if (length(option) && !is.null(cache)) {
    for (nm in names(option))
      rows <- c(rows,.vi_publication_field_rows(option[[nm]], nm, cache))
  } else {
    for (nm in names(option)) rows <- .vi_basis_flatten(option[[nm]], nm, rows)
  }
  .vi_diagnose_rows(rows,basis,invalid_only)
}

.vi_diagnose_rows <- function(rows,basis,invalid_only) {
  empty <- .vi_empty_findings()
  if (!length(rows)) return(empty)
  supplied <- data.table::rbindlist(rows, use.names = TRUE, fill = TRUE)
  keep_rows <- nzchar(supplied$path) & supplied$value_type != "sentinel"
  if (!all(keep_rows)) supplied <- supplied[which(keep_rows)]
  if (!nrow(supplied)) return(empty)
  data.table::set(supplied, j = "property_path", value = gsub("\\[[0-9]+\\]", "", supplied$path, perl = TRUE))
  data.table::set(supplied, j = "index_key", value = sub("\\.[^.]+$", "", supplied$path))
  # Installed rules have one row per native path. Fetch only rule fields;
  # constructing a second table also copied every supplied observation field.
  rules <- basis$rules
  at <- data.table::chmatch(supplied$property_path, rules$property_path)
  if (basis$duplicate_paths) {
    # Preserve the full ordered join for any alternate, non-unique basis.
    joined <- rules[supplied, on="property_path", nomatch=NA]
    rules <- supplied <- joined
    at <- seq_len(nrow(joined))
  }
  filled <- function(column) {
    value <- rules[[column]][at]
    value[is.na(value)] <- FALSE
    value
  }
  accepts_any <- filled("accepts_any")
  accepts_object <- filled("accepts_object")
  accepts_array <- filled("accepts_array")
  accepts_string <- filled("accepts_string")
  accepts_number <- filled("accepts_number")
  accepts_boolean <- filled("accepts_boolean")
  accepts_function <- filled("accepts_function")
  path <- supplied$path
  value_type <- supplied$value_type
  element_type <- supplied$element_type
  member_kinds <- if ("member_kinds" %in% names(supplied)) supplied$member_kinds else rep("", nrow(supplied))
  member_kinds[is.na(member_kinds)] <- ""
  value_length <- supplied$value_length
  value_text <- supplied$value_text
  value_number <- supplied$value_number
  finite <- supplied$finite
  hostile <- supplied$hostile
  parameter_id <- rules$parameter_id[at]
  family <- rules$family[at]
  accepted_type <- rules$accepted_type[at]
  minimum <- rules$minimum[at]
  maximum <- rules$maximum[at]
  allowed_rule_id <- rules$allowed_rule_id[at]
  index_key <- supplied$index_key
  known_id <- !is.na(parameter_id)
  type_match <- accepts_any |
    (value_type == "string" & accepts_string) |
    (value_type == "number" & accepts_number) |
    (value_type == "boolean" & accepts_boolean) |
    (value_type == "function" & accepts_function) |
    (value_type == "object" & accepts_object) |
    (value_type == "array" & (accepts_array | accepts_any))
  type_match[is.na(type_match)] <- FALSE
  element_match <- accepts_any | !nzchar(element_type) |
    (element_type == "number" & (accepts_number | accepts_any)) |
    (element_type == "string" & (accepts_string | accepts_any)) |
    (element_type == "boolean" & (accepts_boolean | accepts_any)) |
    (element_type == "object" & (accepts_object | accepts_any)) |
    (element_type == "function" & (accepts_function | accepts_any))
  element_match[is.na(element_match)] <- FALSE
  keep <- function(hit) {
    hit[is.na(hit)] <- FALSE
    hit
  }
  reason <- rep(NA_character_, nrow(supplied))
  hostile_hit <- !is.na(hostile) & nzchar(hostile)
  reason[hostile_hit] <- hostile[hostile_hit]
  open <- is.na(reason)
  finite_hit <- keep(open & !is.na(finite) & !finite)
  reason[finite_hit] <- "non-finite numbers are refused"
  open <- is.na(reason)
  single <- value_type %in% c("string", "number", "boolean")
  reason[keep(open & known_id & single & value_length > 1 & !accepts_array & !accepts_any)] <- "expected a single value"
  open <- is.na(reason)
  reason[keep(open & known_id & value_type == "array" & element_type != "object" & !accepts_array & !accepts_any)] <- "expected an option object"
  open <- is.na(reason)
  reason[keep(open & known_id & value_type == "array" & element_type == "object" & !accepts_array & !accepts_object & !accepts_any)] <- "expected an option object"
  open <- is.na(reason)
  reason[keep(open & known_id & value_type == "object" & !accepts_object & !accepts_any)] <- "value does not match the option schema"
  open <- is.na(reason)
  primitive <- value_type %in% c("string", "number", "boolean", "function")
  reason[keep(open & known_id & primitive & value_length <= 1 & !type_match)] <- "value does not match the option schema"
  open <- is.na(reason)
  reason[keep(open & known_id & value_type == "array" & (accepts_array | accepts_any) & !element_match & !accepts_any)] <- "value does not match the option schema"
  open <- is.na(reason)
  members_ok <- .vi_basis_members_ok(member_kinds, accepts_string, accepts_number, accepts_boolean, accepts_function, accepts_object)
  reason[keep(open & known_id & value_type == "array" & nzchar(member_kinds) & !accepts_any & !members_ok)] <- "value does not match the option schema"
  open <- is.na(reason)
  # An atomic vector longer than one becomes a JSON array. Its kind is homogeneous.
  reason[keep(open & known_id & single & value_length > 1 & accepts_array & !accepts_any & !element_match)] <- "value does not match the option schema"
  open <- is.na(reason)
  min_ok <- !is.na(minimum) & nzchar(minimum)
  min_hit <- open & known_id & value_type == "number" & value_length == 1 & min_ok & value_number < as.numeric(minimum)
  min_hit[is.na(min_hit)] <- FALSE
  if (any(min_hit)) reason[min_hit] <- paste0("is below ", minimum[min_hit])
  open <- is.na(reason)
  max_ok <- !is.na(maximum) & nzchar(maximum)
  max_hit <- open & known_id & value_type == "number" & value_length == 1 & max_ok & value_number > as.numeric(maximum)
  max_hit[is.na(max_hit)] <- FALSE
  if (any(max_hit)) reason[max_hit] <- paste0("is above ", maximum[max_hit])
  open <- is.na(reason)
  ruled <- open & known_id & !is.na(allowed_rule_id) & nzchar(allowed_rule_id) & value_type == "string"
  if (any(ruled)) {
    ruled_rows <- data.table::data.table(allowed_rule_id = allowed_rule_id[ruled], value_text = value_text[ruled], path = path[ruled])
    bad <- ruled_rows[!basis$allowed, on = .(allowed_rule_id = parameter_id, value_text = value)]
    if (nrow(bad)) reason[path %in% bad$path & is.na(reason)] <- "is not an allowed value"
  }
  reason <- .vi_basis_apply_constraints(reason, parameter_id, value_number, value_length, index_key, basis)
  if (invalid_only && all(is.na(reason))) return(empty)
  suggestion <- rep("", length(reason))
  named <- !is.na(reason)
  suggestion[named & reason == "non-finite numbers are refused"] <- "Replace the non-finite number with a finite value."
  suggestion[named & reason == "expected a single value"] <- "Supply one value."
  suggestion[named & reason == "expected an option object"] <- "Supply one declared scalar or a named option object."
  suggestion[named & reason == "value does not match the option schema"] <- "Supply one of the accepted types for this property."
  suggestion[named & reason == "is not an allowed value"] <- "Use one of the listed allowed values."
  below <- named & startsWith(reason, "is below")
  above <- named & startsWith(reason, "is above")
  if (any(below)) suggestion[below] <- paste0("Use a value of at least ", minimum[below], ".")
  if (any(above)) suggestion[above] <- paste0("Use a value of at most ", maximum[above], ".")
  # allow_unknown is accepted above and does not turn a missing row into an error.
  unknown_keep <- is.na(parameter_id) & is.na(reason)
  refused_keep <- !is.na(reason)
  if (!any(unknown_keep) && !any(refused_keep)) return(empty)
  expected <- ifelse(!is.na(accepted_type) & nzchar(accepted_type), accepted_type, "see types")
  family_out <- ifelse(is.na(family), "common", family)
  parts <- list()
  if (any(refused_keep)) {
    parts[[length(parts) + 1L]] <- data.frame(
      path = path[refused_keep], supplied_type = value_type[refused_keep], supplied_value = value_text[refused_keep],
      expected = expected[refused_keep], family = family_out[refused_keep], status = rep("invalid", sum(refused_keep)),
      reason = reason[refused_keep], suggestion = suggestion[refused_keep],
      parameter_id = parameter_id[refused_keep], stringsAsFactors = FALSE
    )
  }
  if (any(unknown_keep)) {
    parts[[length(parts) + 1L]] <- data.frame(
      path = path[unknown_keep], supplied_type = value_type[unknown_keep], supplied_value = value_text[unknown_keep],
      expected = "", family = rep("common", sum(unknown_keep)), status = rep("unverified", sum(unknown_keep)),
      reason = "", suggestion = "Unverified native property. It is not in the ECharts 6.1.0 registry and is passed through unchanged.",
      parameter_id = rep(NA_character_, sum(unknown_keep)), stringsAsFactors = FALSE
    )
  }
  do.call(rbind, parts)
}

.vi_basis_apply_constraints <- function(reason, parameter_id, value_number, value_length, index_key, basis) {
  rules <- basis$constraints
  if (!nrow(rules) || !length(reason)) return(reason)
  open <- is.na(reason) & !is.na(parameter_id)
  if (!any(open)) return(reason)
  for (i in which(rules$left_parameter_id %in% parameter_id[open])) {
    left_id <- rules$left_parameter_id[[i]]
    left <- which(open & !is.na(parameter_id) & parameter_id == left_id)
    if (!length(left)) next
    operator <- rules$operator[[i]]
    if (identical(operator, "count_gte")) {
      limit <- as.numeric(rules$right_literal[[i]])
      shorter <- value_length[left] < limit
      shorter[is.na(shorter)] <- FALSE
      hit <- left[shorter]
      if (length(hit)) {
        reason[hit] <- rules$diagnostic[[i]]
        open[hit] <- FALSE
      }
      next
    }
    right_id <- rules$right_parameter_id[[i]]
    if (!is.character(right_id) || !nzchar(right_id) || !operator %in% c("lte", "gte", "lt", "gt")) next
    right <- which(open & !is.na(parameter_id) & parameter_id == right_id)
    if (!length(right)) next
    right_key <- index_key[right]
    for (j in left) {
      match_at <- match(index_key[[j]], right_key)
      if (is.na(match_at)) next
      left_value <- value_number[[j]]
      right_value <- value_number[[right[[match_at]]]]
      if (is.na(left_value) || is.na(right_value)) next
      bad <- if (operator == "lte") left_value > right_value else if (operator == "lt") left_value >= right_value else if (operator == "gte") left_value < right_value else left_value <= right_value
      if (isTRUE(bad)) {
        reason[[j]] <- rules$diagnostic[[i]]
        open[[j]] <- FALSE
      }
    }
  }
  reason
}

.vi_basis_refuse <- function(findings) {
  bad <- findings[nzchar(findings$reason), , drop = FALSE]
  if (!nrow(bad)) return(invisible(findings))
  detail <- paste(bad$path, bad$reason)
  .vi_cfg_stop("CONFIG_INVALID", paste(detail, collapse = "; "))
}

.vi_basis_copy <- function(x) {
  if (inherits(x, c("JS_EVAL", "vi_null", "vi_clear", "Date", "POSIXt", "difftime")) || !is.list(x)) return(x)
  if (inherits(x, "vi_replace")) {
    return(structure(list(value = .vi_basis_copy(x$value)), class = c("vi_replace", "list")))
  }
  if (.vi_cfg_is_tuple_grid(x) || .vi_cfg_is_scalar_array(x)) return(x[seq_along(x)])
  y <- lapply(x, .vi_basis_copy)
  if (!is.null(names(x))) names(y) <- names(x)
  y
}

# Plant a trusted defaults tree. The schema resolver merges that tree from an
# empty list, so nested vi_null becomes JSON null and vi_clear drops its key.
# A structural copy would keep those sentinels. Tuple grids and category
# arrays stay leaves; this walk does not visit scientific observations.
.vi_basis_materialize <- function(x) {
  if (is.null(x) || inherits(x, "vi_null")) return(NULL)
  if (inherits(x, "vi_replace")) return(.vi_basis_materialize(x$value))
  if (inherits(x, c("JS_EVAL", "vi_clear", "Date", "POSIXt", "difftime")) || !is.list(x)) return(x)
  if (.vi_cfg_is_tuple_grid(x) || .vi_cfg_is_scalar_array(x)) return(x[seq_along(x)])
  if (.vi_cfg_is_object(x)) {
    y <- list()
    for (nm in names(x)) {
      item <- x[[nm]]
      if (inherits(item, "vi_clear")) next
      if (is.null(item) || inherits(item, "vi_null")) {
        y[nm] <- list(NULL)
        next
      }
      if (inherits(item, "vi_replace")) {
        y[[nm]] <- .vi_basis_materialize(item$value)
        next
      }
      y[[nm]] <- if (!is.object(item) && !is.list(item)) item else .vi_basis_materialize(item)
    }
    return(y)
  }
  if (.vi_cfg_components_of(x)) {
    out <- vector("list", length(x))
    for (i in seq_along(x)) {
      el <- x[[i]]
      if (inherits(el, "vi_clear")) {
        .vi_cfg_stop("CONFIG_LAYER", "clear a component with a path or omit it; array holes are not shifted")
      }
      if (is.null(el) || inherits(el, "vi_null")) {
        out[i] <- list(NULL)
      } else if (inherits(el, "vi_replace")) {
        out[[i]] <- .vi_basis_materialize(el$value)
      } else {
        out[[i]] <- .vi_basis_materialize(el)
      }
    }
    return(out)
  }
  .vi_basis_copy(x)
}

.vi_publication_defaults <- function(option, cache) {
  if (is.null(cache) || !.vi_cfg_is_object(option) || is.object(option) || anyNA(names(option)))
    return(.vi_basis_materialize(option))
  parts <- vector("list",length(option))
  for (i in seq_along(option)) {
    # Preserve the containing key: a NULL, clear, or replacement in an object
    # has different materialization rules to the same value at its root.
    branch <- option[i]
    name <- names(branch)[[1L]]
    last <- cache$last_default[[name]]
    if (!is.null(last) && identical(last$branch, branch, num.eq=FALSE,
                                    single.NA=FALSE, attrib.as.set=FALSE)) {
      parts[[i]] <- unserialize(last$value)
      next
    }
    if (utils::object.size(branch) > 65536 || !.vi_plain_option(branch)) {
      parts[[i]] <- .vi_basis_materialize(branch)
      next
    }
    key <- serialize(branch,NULL,version=3L)
    id <- digest::digest(key,algo="xxhash64",serialize=FALSE)
    hit <- cache$defaults[[id]]
    if (!is.null(hit) && identical(hit$key,key)) {
      parts[[i]] <- unserialize(hit$value)
      next
    }
    value <- .vi_basis_materialize(branch)
    parts[[i]] <- value
    saved <- serialize(value,NULL,version=3L)
    bytes <- length(key)+length(saved)
    bytes <- bytes + as.numeric(utils::object.size(branch))
    if (cache$defaults_bytes+bytes <= 2097152) {
      cache$last_default[[name]] <- list(branch=unserialize(key),value=saved)
      cache$defaults[[id]] <- list(key=key,value=saved)
      cache$defaults_bytes <- cache$defaults_bytes+bytes
    }
  }
  if (!length(parts)) return(list())
  result <- do.call(c,parts)
  if (is.null(result)) list() else result
}

.vi_basis_note <- function(own, path, mode) {
  if (is.null(own) || !nzchar(path)) return(invisible(NULL))
  own[[path]] <- mode
  parent <- path
  repeat {
    parent <- .vi_cfg_path_parent(parent)
    if (!nzchar(parent)) break
    current <- own[[parent]]
    if (identical(current, "tree") || identical(current, "branch")) break
    if (is.null(current)) own[[parent]] <- "branch"
  }
  invisible(NULL)
}

.vi_basis_blocked <- function(own, path, merging_object) {
  if (is.null(own) || !nzchar(path)) return(FALSE)
  mode <- own[[path]]
  if (identical(mode, "leaf") || identical(mode, "tree")) return(TRUE)
  if (!merging_object && identical(mode, "branch")) return(TRUE)
  parent <- path
  repeat {
    parent <- .vi_cfg_path_parent(parent)
    if (!nzchar(parent)) return(FALSE)
    if (identical(own[[parent]], "tree")) return(TRUE)
  }
}

.vi_basis_merge_components <- function(base, patch, layer_path, components, seeds, role, own, record, respect, state) {
  patch_object <- .vi_cfg_is_object(patch)
  base_elems <- if (.vi_cfg_is_object(base)) list(base) else if (.vi_cfg_components_of(base)) base else list()
  patch_elems <- if (patch_object) list(patch) else patch
  out <- vector("list", length(patch_elems))
  seed <- if (identical(role, "axis")) seeds$axis else if (identical(role, "series")) seeds$series else NULL
  for (i in seq_along(patch_elems)) {
    el_path <- paste0(layer_path, "[", i - 1L, "]")
    el <- patch_elems[[i]]
    if (is.null(el) || inherits(el, "vi_null")) {
      if (respect && .vi_basis_blocked(own, el_path, FALSE)) {
        if (i <= length(base_elems)) out[[i]] <- base_elems[[i]]
        if (!is.null(state)) state$displaced <- unique(c(state$displaced, el_path))
        next
      }
      out[i] <- list(NULL)
      if (record) .vi_basis_note(own, el_path, "tree")
      next
    }
    if (inherits(el, "vi_clear")) {
      .vi_cfg_stop("CONFIG_LAYER", "clear a component with a path or omit it; array holes are not shifted")
    }
    replacing <- inherits(el, "vi_replace")
    if (replacing) el <- el$value
    lower <- if (i <= length(base_elems)) base_elems[[i]] else NULL
    lower_object <- !replacing && !is.null(lower) && .vi_cfg_is_object(lower)
    element_object <- !replacing && (patch_object || .vi_cfg_is_object(el))
    if (!lower_object || !element_object) {
      if (respect && .vi_basis_blocked(own, el_path, FALSE)) {
        if (i <= length(base_elems)) out[[i]] <- base_elems[[i]]
        if (!is.null(state)) state$displaced <- unique(c(state$displaced, el_path))
        next
      }
      if (!lower_object && element_object) {
        lower <- if (is.null(seed) || !length(seed)) list() else .vi_basis_copy(seed)
        out[[i]] <- .vi_basis_merge(lower, el, components, seeds, own, record, respect, state, el_path)
      } else {
        out[[i]] <- .vi_basis_copy(el)
        if (record) .vi_basis_note(own, el_path, "tree")
      }
      next
    }
    out[[i]] <- .vi_basis_merge(lower, el, components, seeds, own, record, respect, state, el_path, objects_checked = TRUE)
  }
  if (patch_object && length(out) == 1L) out[[1L]] else out
}

.vi_basis_merge <- function(base, patch, components, seeds, own, record, respect, state, path = "", objects_checked = FALSE) {
  if (inherits(patch, "vi_replace")) patch <- patch$value
  if (is.null(patch) && !nzchar(path)) return(base)
  if (is.list(patch) && !is.data.frame(patch) && !length(patch) && !inherits(patch, c("vi_clear", "vi_null", "vi_replace"))) {
    return(base)
  }
  # Recursive callers have already classified these exact option records.
  # Keep the public/root admission and the special component seed path intact.
  if (!objects_checked) {
    if (!.vi_cfg_is_object(patch)) .vi_cfg_stop("CONFIG_LAYER", "an option layer must be a named list")
    if (!.vi_cfg_is_object(base)) base <- list()
  }
  if (!record && !respect && length(patch)) {
    merged <- .Call(C_pe_merge_options,base,patch,components)
    if (!is.null(merged)) return(merged)
  }
  axis_keys <- if (is.null(seeds$axis_keys)) character() else seeds$axis_keys
  for (nm in names(patch)) {
    item <- patch[[nm]]
    # A plain atomic property cannot request a component merge, a sentinel
    # operation or a path receipt. Avoid classifying it as each of those.
    if (!record && !respect && !is.object(item) && is.atomic(item) && !is.null(item)) {
      base[nm] <- list(item)
      next
    }
    child <- if (nzchar(path)) paste0(path, ".", nm) else nm
    if (inherits(item, "vi_clear")) {
      if (respect && .vi_basis_blocked(own, child, FALSE)) {
        if (!is.null(state)) state$displaced <- unique(c(state$displaced, child))
        next
      }
      base[[nm]] <- NULL
      if (!is.null(state)) state$cleared <- unique(c(state$cleared, child))
      if (record) .vi_basis_note(own, child, "tree")
      next
    }
    if (is.null(item) || inherits(item, "vi_null")) {
      if (respect && .vi_basis_blocked(own, child, FALSE)) {
        if (!is.null(state)) state$displaced <- unique(c(state$displaced, child))
        next
      }
      base[nm] <- list(NULL)
      if (record) .vi_basis_note(own, child, "tree")
      next
    }
    replacing <- inherits(item, "vi_replace")
    if (replacing) item <- item$value
    object_item <- !replacing && .vi_cfg_is_object(item)
    component <- !replacing && nm %in% components && (object_item || .vi_cfg_components_of(item))
    # Component arrays have their own merge below. Either kind of object has
    # the same ownership check, so inspect the base only for ordinary objects.
    merging_object <- !component && object_item && (is.null(base[[nm]]) || .vi_cfg_is_object(base[[nm]]))
    if (respect && .vi_basis_blocked(own, child, merging_object || component)) {
      if (!is.null(state)) state$displaced <- unique(c(state$displaced, child))
      next
    }
    if (component) {
      # An authored dataZoom replaces the heatmap's generated category window.
      # That window is a disabled placeholder the widget fits only while
      # viCategoryAuto remains true. Merging onto it keeps the locked range
      # after the fitter is turned off.
      if (identical(nm, "dataZoom") && isTRUE(base$grid$viCategoryAuto)) {
        zooms <- if (.vi_cfg_is_object(base$dataZoom)) list(base$dataZoom) else if (.vi_cfg_components_of(base$dataZoom)) base$dataZoom else list()
        generated <- length(zooms) > 0L && all(vapply(zooms, function(z) is.list(z) && is.character(z$id) && length(z$id) == 1L && startsWith(z$id, "vi-category-"), logical(1)))
        incoming <- if (.vi_cfg_is_object(item)) list(item) else if (.vi_cfg_components_of(item)) item else list()
        existing_ids <- vapply(zooms, function(z) if (is.character(z$id) && length(z$id) == 1L) z$id else "", character(1))
        addresses <- length(incoming) > 0L && all(vapply(incoming, function(z) is.list(z) && is.character(z$id) && length(z$id) == 1L && z$id %in% existing_ids, logical(1)))
        if (isTRUE(generated) && !isTRUE(addresses)) {
          base$dataZoom <- .vi_basis_copy(item)
          base$grid$viCategoryAuto <- FALSE
          if (record) .vi_basis_note(own, child, "tree")
          next
        }
      }
      role <- if (nm %in% axis_keys) "axis" else if (identical(nm, "series")) "series" else NULL
      base[nm] <- list(.vi_basis_merge_components(base[[nm]], item, child, components, seeds, role, own, record, respect, state))
      next
    }
    if (merging_object) {
      if (is.null(base[[nm]])) base[[nm]] <- list()
      base[[nm]] <- .vi_basis_merge(base[[nm]], item, components, seeds, own, record, respect, state, child, objects_checked = TRUE)
      next
    }
    base[nm] <- list(.vi_basis_copy(item))
    if (record) .vi_basis_note(own, child, "tree")
  }
  base
}

.vi_basis_theme_option <- function(option, theme, components, seeds, state, stack = character(), depth = 0L) {
  if (is.null(theme)) return(option)
  if (depth > 12L) .vi_cfg_stop("CONFIG_THEME", "theme inheritance is deeper than 12")
  theme <- .vi_cfg_as_theme(theme)
  if (!is.null(theme$name)) {
    if (theme$name %in% stack) .vi_cfg_stop("CONFIG_THEME", paste("theme cycle at", theme$name))
    stack <- c(stack, theme$name)
  }
  for (parent in .vi_cfg_theme_parents(theme$extends)) {
    option <- .vi_basis_theme_option(option, parent, components, seeds, state, stack, depth + 1L)
  }
  if (length(theme$option)) {
    option <- .vi_basis_merge(option, theme$option, components, seeds, NULL, FALSE, FALSE, state, "")
  }
  option
}

.vi_basis_roles <- function(defaults, theme, depth = 0L, stack = character()) {
  axis <- if (length(defaults$axis)) .vi_basis_materialize(defaults$axis) else list()
  series <- if (length(defaults$series)) .vi_basis_materialize(defaults$series) else list()
  if (is.null(theme)) return(list(axis = axis, series = series))
  if (depth > 12L) .vi_cfg_stop("CONFIG_THEME", "theme inheritance is deeper than 12")
  theme <- .vi_cfg_as_theme(theme)
  if (!is.null(theme$name)) {
    if (theme$name %in% stack) .vi_cfg_stop("CONFIG_THEME", paste("theme cycle at", theme$name))
    stack <- c(stack, theme$name)
  }
  for (parent in .vi_cfg_theme_parents(theme$extends)) {
    parent_roles <- .vi_basis_roles(list(axis = axis, series = series), parent, depth + 1L, stack)
    axis <- parent_roles$axis
    series <- parent_roles$series
  }
  if (length(theme$axis)) axis <- .vi_basis_merge(axis, theme$axis, character(), list(), NULL, FALSE, FALSE, NULL, "")
  if (length(theme$series)) series <- .vi_basis_merge(series, theme$series, character(), list(), NULL, FALSE, FALSE, NULL, "")
  list(axis = axis, series = series)
}

.vi_basis_family <- function(option, family, components, seeds, state, depth = 0L) {
  if (is.null(family)) return(option)
  if (is.character(family) && length(family) == 1L) family <- vi_config_family(family)
  if (!inherits(family, "vi_config_family")) .vi_cfg_stop("CONFIG_FAMILY", "family must be a family name or vi_config_family()")
  if (depth > 12L) .vi_cfg_stop("CONFIG_FAMILY", "family inheritance is deeper than 12")
  if (!is.null(family$extends)) option <- .vi_basis_family(option, family$extends, components, seeds, state, depth + 1L)
  if (!is.null(family$preset)) option <- .vi_basis_merge(option, family$preset, components, seeds, NULL, FALSE, FALSE, state, "")
  if (!is.null(family$option)) option <- .vi_basis_merge(option, family$option, components, seeds, NULL, FALSE, FALSE, state, "")
  option
}

.vi_basis_series <- function(option, overrides, components, seeds, own, state) {
  if (!length(overrides)) return(option)
  found <- option[["series"]]
  if (is.null(found)) {
    for (override in overrides) {
      state$invalid <- c(state$invalid, list(list(path = "series", reason = "series override has no series to modify")))
    }
    return(option)
  }
  boxed <- .vi_cfg_series_elements(found)
  elements <- boxed$elements
  for (override in overrides) {
    at <- .vi_cfg_match_series(elements, override$target, override$by)
    label <- if (is.numeric(override$target)) as.character(override$target) else override$target
    if (length(at) != 1L || is.na(at[[1L]])) {
      reason <- if (length(at) > 1L) "series override target is ambiguous" else "series override target was not found"
      state$invalid <- c(state$invalid, list(list(path = paste0("series:", label), reason = reason)))
      next
    }
    el_path <- paste0("series[", at - 1L, "]")
    elements[[at]] <- .vi_basis_merge(elements[[at]], override$option, components, seeds, own, FALSE, TRUE, state, el_path)
  }
  option[c("series")] <- list(if (boxed$object && length(elements) == 1L) elements[[1L]] else elements)
  option
}

.vi_basis_mismatch <- function(oracle, basis, path = "") {
  if (identical(oracle, basis)) return("")
  if (.vi_cfg_is_tuple_grid(oracle) || .vi_cfg_is_tuple_grid(basis) || .vi_cfg_is_scalar_array(oracle) || .vi_cfg_is_scalar_array(basis)) {
    return(paste0(if (nzchar(path)) path else "(root)", " data differs"))
  }
  if (.vi_cfg_is_object(oracle) && .vi_cfg_is_object(basis)) {
    only_oracle <- setdiff(names(oracle), names(basis))
    only_basis <- setdiff(names(basis), names(oracle))
    if (length(only_oracle) || length(only_basis)) {
      return(paste0(if (nzchar(path)) path else "(root)", " keys +", paste(only_basis, collapse = ","), " -", paste(only_oracle, collapse = ",")))
    }
    for (key in names(oracle)) {
      child <- if (nzchar(path)) paste0(path, ".", key) else key
      if (!identical(oracle[[key]], basis[[key]])) {
        hit <- .vi_basis_mismatch(oracle[[key]], basis[[key]], child)
        if (nzchar(hit)) return(hit)
      }
    }
    return(paste0(if (nzchar(path)) path else "(root)", " differs"))
  }
  if (is.list(oracle) && is.list(basis) && length(oracle) == length(basis) && length(oracle)) {
    for (i in seq_along(oracle)) {
      hit <- .vi_basis_mismatch(oracle[[i]], basis[[i]], paste0(path, "[", i - 1L, "]"))
      if (nzchar(hit)) return(hit)
    }
  }
  if (is.list(oracle) && is.list(basis) && length(oracle) != length(basis)) {
    return(paste0(path, " length ", length(oracle), " vs ", length(basis)))
  }
  paste0(if (nzchar(path)) path else "(root)", " differs")
}

# NULL selects PlotEngine's fixed presentation defaults. No caller-owned tree
# participates in this branch. Keep a private template and return a detached
# copy so edits by reference cannot affect a later chart.
.vi_builtin_layers <- local({
  template <- NULL
  function() {
    if (is.null(template)) {
      defaults <- vi_presentation_defaults()
      template <<- list(option=.vi_basis_materialize(defaults$option),
                        axis=.vi_basis_materialize(defaults$axis),
                        series=.vi_basis_materialize(defaults$series))
    }
    data.table::copy(template)
  }
})

.vi_basis_compute <- function(user = list(),
                              series = NULL,
                              family = NULL,
                              reusable = NULL,
                              theme = NULL,
                              defaults = NULL,
                              allow_unknown = TRUE,
                              validate = TRUE, option_only = FALSE) {
  if (is.null(user)) user <- list()
  vi_reject_foreign(user)
  .vi_cfg_check_object(user, "user option")
  builtin <- is.null(defaults)
  defs <- if (builtin) .vi_builtin_layers() else .vi_cfg_normalize_defaults(defaults)
  components <- .vi_cfg_component_keys()
  roles <- if (builtin && is.null(theme)) defs else .vi_basis_roles(defs, theme)
  seeds <- list(axis = roles$axis, series = roles$series, axis_keys = .vi_cfg_chr(.vi_cfg_header()$axis_components))
  state <- new.env(parent = emptyenv())
  state$cleared <- character()
  state$displaced <- character()
  state$invalid <- list()
  option <- if (builtin) defs$option else if (length(defs$option)) .vi_publication_defaults(defs$option,.vi_cfg_env$publication_cache) else list()
  option <- .vi_basis_theme_option(option, theme, components, seeds, state)
  fragments <- .vi_cfg_box(reusable, "vi_config_reuse", "reusable")
  for (fragment in fragments) {
    option <- .vi_basis_merge(option, fragment$option, components, seeds, NULL, FALSE, FALSE, state, "")
  }
  option <- .vi_basis_family(option, family, components, seeds, state)
  user_findings <- if (isTRUE(validate) && length(user)) .vi_config_diagnose(user, allow_unknown, invalid_only = option_only) else NULL
  if (!is.null(user_findings)) .vi_basis_refuse(user_findings)
  overrides <- .vi_cfg_box(series, "vi_series_override", "series")
  if (isTRUE(validate) && length(overrides)) {
    for (override in overrides) .vi_basis_refuse(.vi_config_diagnose(override$option, allow_unknown, invalid_only = TRUE))
  }
  # Only later series overrides query ownership of paths in the user layer.
  track_paths <- length(overrides) > 0L
  own <- if (track_paths) new.env(parent = emptyenv()) else NULL
  option <- .vi_basis_merge(option, user, components, seeds, own, track_paths, FALSE, state, "")
  option <- .vi_basis_series(option, overrides, components, seeds, own, state)
  if (!is.null(option[["dataset"]])) option["dataset"] <- list(.vi_cfg_seal_datasets(option[["dataset"]]))
  if (length(state$invalid)) {
    .vi_cfg_stop("CONFIG_INVALID", paste(vapply(state$invalid, function(item) paste(item$path, item$reason), character(1)), collapse = "; "))
  }
  if (isTRUE(.vi_cfg_env$basis_oracle)) {
    if (!isTRUE(validate)) .vi_cfg_env$preview_merge <- TRUE
    oracle <- tryCatch(
      vi_resolve_config(
        user = user, series = series, family = family, reusable = reusable,
        theme = theme, defaults = defaults, allow_unknown = allow_unknown
      ),
      finally = if (!isTRUE(validate)) .vi_cfg_env$preview_merge <- NULL
    )
    if (!identical(oracle$option, option)) {
      .vi_cfg_env$basis_mismatch <- .vi_basis_mismatch(oracle$option, option)
      if (isTRUE(.vi_cfg_env$basis_oracle_stop)) .vi_cfg_stop("BASIS_MISMATCH", .vi_cfg_env$basis_mismatch)
    }
  }
  if (option_only) return(list(option = option))
  findings <- if (!is.null(user_findings)) user_findings else data.frame(reason = character(), path = character())
  unknown <- if (nrow(findings)) findings$path[!nzchar(findings$reason) & is.na(findings$parameter_id)] else character()
  explicit_null <- .vi_cfg_scan_null(option, "", character())
  winners <- list()
  report <- structure(list(
    conflicts = list(),
    invalid = state$invalid,
    cleared = sort(unique(state$cleared)),
    explicit_null = sort(unique(explicit_null)),
    unknown = sort(unique(unknown)),
    displaced = lapply(state$displaced, function(path) list(path = path, from = "user", to = "series")),
    winners = winners
  ), class = c("vi_config_report", "list"))
  structure(list(
    contract = "plotengine.config",
    version = "0.3.0",
    option = option,
    report = report
  ), class = c("vi_resolved_config", "list"))
}

#' Share repeated native option resolutions during one publication
#'
#' @param expr An expression that constructs or inspects PlotEngine charts.
#' @return The value of expr. The bounded cache is discarded on return or error.
#' @export
WithOptionCache <- function(expr) {
  if (!is.null(.vi_cfg_env$publication_cache)) return(force(expr))
  cache <- new.env(parent=emptyenv())
  cache$entries <- new.env(hash=TRUE,parent=emptyenv())
  cache$bytes <- 0
  cache$fields <- new.env(hash=TRUE,parent=emptyenv())
  cache$defaults <- new.env(hash=TRUE,parent=emptyenv())
  cache$last_default <- new.env(hash=TRUE,parent=emptyenv())
  cache$defaults_bytes <- 0
  cache$field_bytes <- 0
  .vi_cfg_env$publication_cache <- cache
  on.exit(.vi_cfg_env$publication_cache <- NULL)
  force(expr)
}

# Only ordinary, value-semantic input can bypass a fresh resolution. A class
# may supply dynamic accessors or methods even when its serialized bytes match.
.vi_plain_option <- function(x) {
  if (is.list(x) && .Call(C_pe_plain_option, x)) return(TRUE)
  # The leaves of a resolved style are mostly attribute-free scalar values.
  # Their storage type settles eligibility without allocating attribute names.
  if (is.null(attributes(x)) && !is.list(x))
    return(typeof(x) %in% c("NULL","logical","integer","double","character","raw"))
  if (is.object(x)) {
    cls <- class(x)
    typed_list <- length(cls)==2L && cls[2L]=='list' &&
      cls[1L] %in% c('vi_config_family','vi_config_reuse','vi_theme_spec','vi_config_theme','vi_series_override','vi_null','vi_clear','vi_replace')
    if (!typed_list && !(identical(cls,'JS_EVAL') && typeof(x)=='character')) return(FALSE)
    x <- unclass(x)
    if (identical(cls,'JS_EVAL')) {
      for (flag in c('vi_library','vi_columns_safe','vi_authorized')) {
        if (identical(attr(x,flag,exact=TRUE),TRUE)) attr(x,flag) <- NULL
      }
    }
  }
  if (any(!names(attributes(x)) %in% 'names')) return(FALSE)
  if (is.list(x)) return(all(vapply(x, .vi_plain_option, logical(1))))
  is.null(x) || typeof(x) %in% c('logical','integer','double','character','raw')
}

# An empty typed theme is commonly emitted for an ordinary Cartesian design.
# It contributes neither parent layers nor role defaults.
.vi_empty_theme <- structure(list(name=NULL, option=list(), axis=list(),
                                  series=list(), extends=NULL),
                             class=c("vi_config_theme","list"))

.vi_basis_resolve <- function(user=list(), series=NULL, family=NULL, reusable=NULL,
                              theme=NULL, defaults=NULL, allow_unknown=TRUE, validate=TRUE, option_only=FALSE) {
  cache <- .vi_cfg_env$publication_cache
  if (identical(theme, .vi_empty_theme)) theme <- NULL
  compute <- function() .vi_basis_compute(user,series,family,reusable,theme,defaults,allow_unknown,validate,option_only)
  if (is.null(cache) || isTRUE(.vi_cfg_env$basis_oracle) || isTRUE(.vi_cfg_env$force_resolve)) return(compute())
  args <- list(user,series,family,reusable,theme,defaults,allow_unknown,validate,option_only)
  # Scope reuse to small declarative layers. Skip object graphs with reference
  # semantics; both key and value are snapshots, independent of caller edits.
  if (as.numeric(utils::object.size(args)) > 1048576) return(compute())
  has_reference <- FALSE
  key <- serialize(args,NULL,version=3L,refhook=function(x) {
    has_reference <<- TRUE
    "uncached"
  })
  if (has_reference) return(compute())
  id <- digest::digest(key,algo="xxhash64",serialize=FALSE)
  entry <- cache$entries[[id]]
  if (!is.null(entry) && identical(key,entry$key)) {
    if (is.null(entry$plain)) {
      entry$plain <- .vi_plain_option(args)
      cache$entries[[id]] <- entry
    }
    if (entry$plain) return(unserialize(entry$value))
    return(compute())
  }
  result <- compute()
  value <- serialize(result,NULL,version=3L,refhook=function(x) {
    has_reference <<- TRUE
    "uncached"
  })
  bytes <- length(key)+length(value)
  if (!has_reference && bytes <= 262144) {
    if (cache$bytes+bytes > 8388608) {
      cache$entries <- new.env(hash=TRUE,parent=emptyenv())
      cache$bytes <- 0
    }
    cache$entries[[id]] <- list(key=key,value=value)
    cache$bytes <- cache$bytes+bytes
  }
  result
}
