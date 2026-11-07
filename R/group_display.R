# One group column, one display choice. Multi-chart displays reuse the
# existing partition and Display/tabs/sections composition.

.vi_group_ids <- function(levels) {
 raw <- as.character(levels)
 if (all(grepl("^[A-Za-z][A-Za-z0-9_-]*$", raw)) && !anyDuplicated(raw)) return(unname(raw))
 used <- character()
 vapply(seq_along(raw), function(i) {
  stem <- gsub("[^A-Za-z0-9_-]", "_", raw[[i]])
  if (!grepl("^[A-Za-z]", stem)) stem <- paste0("g_", stem)
  if (!nzchar(stem)) stem <- paste0("g_", i)
  candidate <- stem
  n <- 2L
  while (candidate %in% used) { candidate <- paste0(stem, "_", n); n <- n + 1L }
  used <<- c(used, candidate)
  candidate
 }, "")
}

.vi_display_spec <- function(display) {
 if (is.character(display) && length(display) == 1L && !is.na(display) && nzchar(display)) {
  mode <- display
  extra <- list()
 } else if (is.list(display) && !is.data.frame(display)) {
  named <- names(display)
  mode <- NULL
  if (!is.null(named) && "type" %in% named) mode <- display$type
  else if (!is.null(named) && "mode" %in% named) mode <- display$mode
  else if (length(display) && (is.null(named) || !nzchar(named[[1L]]))) mode <- display[[1L]]
  if (!is.character(mode) || length(mode) != 1L || is.na(mode) || !nzchar(mode))
   stop("VI_DISPLAY: display requires single, grid, tabs, or sections", call. = FALSE)
  extra <- if (is.null(named)) list() else display[setdiff(named, c("type", "mode", ""))]
 } else stop("VI_DISPLAY: display requires single, grid, tabs, or sections", call. = FALSE)
 aliases <- c(single = "single", grid = "grid", board = "grid", tabs = "tabs", sections = "sections")
 if (!mode %in% names(aliases)) stop("VI_DISPLAY: display requires single, grid, tabs, or sections", call. = FALSE)
 mode <- unname(aliases[[mode]])
 allowed <- c("columns", "layout", "widths", "breakpoints", "ids", "gap", "min_column", "row_height", "aspects", "height", "label")
 unknown <- setdiff(names(extra), allowed)
 if (length(unknown)) stop("VI_DISPLAY: unknown layout field ", paste(unknown, collapse = ", "), call. = FALSE)
 spatial <- c("columns", "layout", "widths", "breakpoints", "aspects", "ids", "min_column", "row_height", "gap")
 if (!identical(mode, "grid") && length(intersect(names(extra), spatial)))
  stop("VI_DISPLAY: spatial layout belongs on display type grid", call. = FALSE)
 list(mode = mode, extra = extra)
}

.vi_distinct_numeric_text <- function(values) {
 shown <- as.character(values)
 ambiguous <- unique(shown[duplicated(shown) | duplicated(shown, fromLast = TRUE)])
 if (!length(ambiguous)) return(shown)
 at <- shown %in% ambiguous
 shown[at] <- vapply(values[at], function(z) format(z, digits = 17, trim = TRUE), "")
 shown
}

.vi_present_groups <- function(series = TRUE, roles = c("XVar", "YVar")) {
 parent <- parent.frame()
 display <- parent$display
 group <- parent$group
 group_set <- is.character(group) && length(group) == 1L && !is.na(group) && nzchar(group)
 if (is.null(display) || identical(display, "single")) {
  if (!series && group_set) {
   head <- sys.call(-1L)[[1L]]
   called <- if(is.function(head)) "This chart" else as.character(head)
   stop("VI_DISPLAY: ", called[[length(called)]], " keeps each group in its own chart. Use display \"grid\", \"tabs\", or \"sections\".", call. = FALSE)
  }
  return(NULL)
 }
 spec <- .vi_display_spec(display)
 if (identical(spec$mode, "single")) {
  if (!series && group_set) {
   head <- sys.call(-1L)[[1L]]
   called <- if(is.function(head)) "This chart" else as.character(head)
   stop("VI_DISPLAY: ", called[[length(called)]], " keeps each group in its own chart. Use display \"grid\", \"tabs\", or \"sections\".", call. = FALSE)
  }
  return(NULL)
 }
 if (!group_set)
  stop("VI_DISPLAY: name one group column when display partitions charts", call. = FALSE)
 fn <- sys.function(-1L)
 formals_names <- names(formals(fn))
 primary <- if (identical(formals_names[[1L]], "data")) "data" else "dt"
 source <- parent[[primary]]
 prepared <- if (inherits(source, "vi_prepared_data")) source else vi_data_snapshot(source)
 if (!group %in% names(prepared$data))
  stop("VI_DISPLAY: unknown group column ", group, call. = FALSE)
 if (!nrow(prepared$data)) stop("VI_DISPLAY: group has no observed levels", call. = FALSE)
 parts <- vi_partition_series(prepared, group, retain_groups = TRUE)
 if (!length(parts)) stop("VI_DISPLAY: group has no observed levels", call. = FALSE)
 raw <- lapply(parts, function(p) p$metadata$partition$key[[group]])
 keys <- vapply(raw, function(v) as.character(if (length(v) > 1L) v[[1L]] else v)[[1L]], "")
 col <- prepared$data[[group]]
 if ((is.character(col) || is.factor(col)) && any(!nzchar(as.character(col))))
  stop("VI_DISPLAY: group values must be present on every supplied row", call. = FALSE)
 if (is.character(col) || is.factor(col)) {
  order_levels <- .vi_category_levels(col, "group")
  order_levels <- order_levels[order_levels %in% keys]
  parts <- parts[match(order_levels, keys)]
  keys <- as.character(order_levels)
 } else if (is.numeric(col) && is.null(attr(col, "class"))) {
  nums <- vapply(raw, function(v) as.numeric(if (length(v) > 1L) v[[1L]] else v)[[1L]], numeric(1))
  keys <- .vi_distinct_numeric_text(nums)
 }
 if(inherits(col,"POSIXct")&&anyDuplicated(keys)) {
  keys<-vapply(raw,function(v)paste0(format(v[[1L]],"%Y-%m-%dT%H:%M:%OS6%z")," [",sprintf("%.17g",as.numeric(v[[1L]]))," seconds since Unix epoch]"),"")
 }
 keys <- unname(keys)
 ids <- if (!is.null(spec$extra$ids)) spec$extra$ids else .vi_group_ids(keys)
 call_names <- names(match.call(definition = fn, call = sys.call(-1L)))
 skip <- unique(c("", "display", "group", "dt", "data", "title", "x", "y",
  "value", "label", "lower", "upper", "count", "q1", "median", "q3", roles))
 role_alias <- c(ZVar="z", XEnd="xend", YEnd="yend")
 skip <- unique(c(skip, unname(role_alias[intersect(names(role_alias), roles)])))
 forward <- setdiff(call_names, skip)
 charts <- lapply(seq_along(parts), function(i) {
  level <- keys[[i]]
  args <- list()
  if ("title" %in% call_names) args$title <- parent$title
  args[[primary]] <- parts[[i]]$data
  for (role in roles) if (role %in% formals_names) args[[role]] <- parent[[role]]
  for (n in forward) args[[n]] <- parent[[n]]
  builder<-attr(fn,"plotengine_group_builder")
  if(is.function(builder))builder(parts[[i]]$data,level) else do.call(fn,args)
 })
 extra <- spec$extra
 height <- extra$height
 if (is.null(height)) {
  h <- parent$height
  height <- if (is.null(h)) "460px" else if (is.numeric(h)) paste0(h, "px") else h
 }
 if (identical(spec$mode, "tabs"))
  return(vi_tabs(stats::setNames(charts, ids), titles = keys, height = height, label = if (is.null(extra$label)) "Grouped views" else extra$label))
 if (identical(spec$mode, "sections")) {
  if (is.null(height) || identical(height, "auto")) height <- "460px"
  sections <- lapply(charts, function(chart) if (inherits(chart, "vi_board")) list(chart) else chart)
  return(vi_sections(stats::setNames(sections, ids), titles = keys, height = height))
 }
 placement <- list(ids = ids, height = if (is.null(extra$height)) "auto" else extra$height)
 for (n in c("columns", "layout", "widths", "breakpoints", "gap", "min_column", "row_height", "aspects"))
  if (!is.null(extra[[n]])) placement[[n]] <- extra[[n]]
 board <- do.call(.pe_display_engine, c(unname(charts), placement))
 board$partition_labels <- keys
 board
}
