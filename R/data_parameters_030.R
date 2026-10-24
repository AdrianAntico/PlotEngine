# Dots-owned data parameter semantics. No chart construction or option merging.
.vi_settings_validate <- function(x) {
  fields <- c("mode", "by", "statistics", "missing", "category_order")
  if (!inherits(x, "vi_data_settings") || !is.list(x) ||
      !identical(sort(names(x)), sort(fields)))
    .vi_data_stop("INVALID_DATA_SETTINGS", "settings", "use vi_data_settings() with known fields")
  if (!.vi_scalar_text(x$mode) || !x$mode %in% c("retain", "aggregate"))
    .vi_data_stop("INVALID_MODE", "mode", "choose retain or aggregate")
  if (x$mode == "retain" && any(!vapply(x[c("by","statistics","missing")], is.null, logical(1))))
    .vi_data_stop("CONFLICTING_AGGREGATION", "mode", "retain cannot include aggregation controls")
  if (x$mode == "aggregate") {
    if (!is.character(x$by) || !length(x$by) || anyNA(x$by) || any(!nzchar(x$by)) || anyDuplicated(x$by))
      .vi_data_stop("INVALID_GROUP_KEYS", "by", "aggregate requires explicit distinct keys")
    z <- x$statistics
    if (!is.list(z) || is.data.frame(z) || !length(z) || is.null(names(z)) || anyNA(names(z)) || any(!nzchar(names(z))) || anyDuplicated(names(z)))
      .vi_data_stop("INVALID_STATISTICS", "statistics", "requires named output specifications")
    for (a in z) if (!is.list(a) || !identical(sort(names(a)), c("column","method")) ||
      !.vi_scalar_text(a$column) || !.vi_scalar_text(a$method) || !a$method %in% c("sum","mean","min","max","n_observed","n_missing"))
      .vi_data_stop("INVALID_STATISTICS", "statistics", "use supported column/method specifications")
    if (!.vi_scalar_text(x$missing) || !x$missing %in% c("reject","omit","propagate"))
      .vi_data_stop("INVALID_MISSING_POLICY", "missing", "aggregate requires reject, omit or propagate")
  }
  z <- x$category_order
  if (!is.null(z)) {
    if (!is.list(z) || is.data.frame(z) || !length(z) || is.null(names(z)) || anyNA(names(z)) || any(!nzchar(names(z))) || anyDuplicated(names(z)))
      .vi_data_stop("INVALID_CATEGORY_ORDER", "category_order", "use a named list of x/series levels")
    for (a in z) if (!is.character(a) || anyNA(a) || anyDuplicated(a))
      .vi_data_stop("INVALID_LEVELS", "category_order", "levels must be distinct nonmissing labels")
  }
  invisible(x)
}
vi_data_settings <- function(mode="retain", by=NULL, statistics=NULL, missing=NULL, category_order=NULL) {
  out <- structure(list(mode=mode, by=by, statistics=statistics, missing=missing, category_order=category_order), class=c("vi_data_settings","list"))
  .vi_settings_validate(out)
  data.table::copy(out)
}
.vi_mapping_roles <- function(metadata, x, y, series) {
  expected <- list(x=list(vi_ref(x)), y=lapply(y,vi_ref), group=if(is.null(series))NULL else list(vi_ref(series)))
  for (n in names(expected)) {
    actual <- metadata$roles[[n]]
    if (is.null(actual)) next
    if (is.list(actual) && all(c("table","column") %in% names(actual))) actual <- list(actual)
    if (!identical(actual,expected[[n]]))
      .vi_data_stop("ROLE_MISMATCH", paste0("roles$",n), "explicit mapping conflicts with declared analytical roles")
  }
  invisible(expected)
}
vi_prepare_plot_data <- function(data, x, y, series=NULL, mode="retain", by=NULL,
                                 statistics=NULL, missing=NULL, category_order=NULL,
                                 metadata=list(), settings=NULL) {
  if (!is.null(settings)) {
    if (!missing(mode) || !missing(by) || !missing(statistics) || !missing(missing) || !missing(category_order))
      .vi_data_stop("CONFLICTING_DATA_SETTINGS", "settings", "resolve explicit policy overrides before preparation")
    .vi_settings_validate(settings)
    policy <- data.table::copy(settings)
  } else policy <- vi_data_settings(mode,by,statistics,missing,category_order)
  if (!.vi_scalar_text(x) || !is.character(y) || !length(y) || anyNA(y) || any(!nzchar(y)) || anyDuplicated(y) ||
      (!is.null(series) && !.vi_scalar_text(series)) || anyDuplicated(c(x,y,series)))
    .vi_data_stop("INVALID_MAPPING", "x/y/series", "use distinct primary-table column names")
  if (!is.list(metadata) || is.data.frame(metadata) || (length(metadata) && (is.null(names(metadata)) || anyNA(names(metadata)) || any(!nzchar(names(metadata))) || anyDuplicated(names(metadata)))))
    .vi_data_stop("INVALID_METADATA", "metadata", "requires a uniquely named list")
  prepared <- inherits(data,"vi_prepared_data")
  if (prepared) {
    vi_validate_data(data)
    if (length(metadata)) .vi_data_stop("METADATA_REPLACEMENT", "metadata", "prepared metadata cannot be replaced")
    if (policy$mode != "retain") .vi_data_stop("ANALYTICAL_TRANSFORM", "mode", "aggregate raw values explicitly; supplied analytical envelopes cannot be reaggregated")
    m <- data$metadata; d <- data$data
  } else {
    .vi_table_check(data); d <- data.table::as.data.table(data); m <- metadata
    # Validate metadata without copying or modifying the caller table.
    probe <- structure(list(schema_version="0.1.0",data=d,metadata=m,tables=NULL),class=c("vi_prepared_data","list"))
    vi_validate_data(probe)
  }
  .vi_columns(d,c(x,series),"x/series")
  if (!is.null(policy$category_order) && any(!names(policy$category_order) %in% c(x,series)))
    .vi_data_stop("CATEGORY_MAPPING", "category_order", "order only the mapped x or series column")
  if (policy$mode == "retain") {
    .vi_columns(d,y,"y")
    for (n in y) if (!.vi_plain_numeric(d[[n]])) .vi_data_stop("ROLE_TYPE",n,"y must be a plain numeric measure; no implicit coercion")
    .vi_mapping_roles(m,x,y,series)
    out <- if (prepared) vi_prepare_data(d,m,data$tables) else {
      roles <- list(x=vi_ref(x),y=if(length(y)==1L)vi_ref(y) else lapply(y,vi_ref))
      if (!is.null(series)) roles$group <- vi_ref(series)
      for (n in names(roles)) if (is.null(m$roles[[n]])) m$roles[[n]] <- roles[[n]]
      vi_prepare_data(d,m)
    }
  } else {
    if (!setequal(policy$by,c(x,series))) .vi_data_stop("GROUP_MAPPING", "by", "keys must be exactly x plus explicitly mapped series")
    if (!identical(names(policy$statistics),y)) .vi_data_stop("OUTPUT_MAPPING", "y", "y must name the ordered statistics outputs")
    if (any(!names(m) %in% c("source","units")))
      .vi_data_stop("ANALYTICAL_TRANSFORM", "metadata", "aggregate accepts only source and input units; do not discard roles, intervals or other analytical metadata")
    sources <- unique(vapply(policy$statistics,`[[`,character(1),"column"))
    .vi_columns(d,sources,"statistics")
    units <- NULL
    if (length(m$units)) {
      allowed <- c(policy$by,sources)
      if (any(vapply(m$units,function(u)!identical(u$ref$table,"data") || !u$ref$column %in% allowed,logical(1))))
        .vi_data_stop("UNIT_MAPPING", "units", "unit records must refer to retained keys or source measures")
      measure_units <- Filter(function(u)u$ref$column %in% sources,m$units)
      if (length(measure_units)) {
        units <- vapply(measure_units,`[[`,character(1),"unit")
        names(units) <- vapply(measure_units,function(u)u$ref$column,character(1))
        if (!all(sources %in% names(units))) .vi_data_stop("INVALID_UNITS","units","declare all source measure units or leave all unknown")
      }
    }
    out <- vi_group_statistics(d,policy$by,policy$statistics,policy$missing,units,m$source)
    key_units <- Filter(function(u)u$ref$column %in% policy$by,m$units)
    out$metadata$units <- c(out$metadata$units,key_units)
    out$metadata$roles <- list(x=vi_ref(x),y=if(length(y)==1L)vi_ref(y) else lapply(y,vi_ref))
    if (!is.null(series)) out$metadata$roles$group <- vi_ref(series)
    vi_validate_data(out)
  }
  for (n in names(policy$category_order)) out <- vi_order_categories(out,n,policy$category_order[[n]])
  # Admission does not change values; it refuses unsafe types and nonfinite payloads.
  vi_data_payload(out)
  out
}
