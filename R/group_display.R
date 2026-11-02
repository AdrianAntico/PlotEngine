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

.vi_present_groups <- function() {
 parent <- parent.frame()
 display <- parent$display
 if (is.null(display) || identical(display, "single")) return(NULL)
 spec <- .vi_display_spec(display)
 if (identical(spec$mode, "single")) return(NULL)
 group <- parent$group
 if (!is.character(group) || length(group) != 1L || is.na(group) || !nzchar(group))
  stop("VI_DISPLAY: name one group column when display partitions charts", call. = FALSE)
 dt <- parent$dt
 prepared <- if (inherits(dt, "vi_prepared_data")) dt else vi_data_snapshot(dt)
 parts <- vi_partition_series(prepared, group, retain_groups = TRUE)
 if (!length(parts)) stop("VI_DISPLAY: group has no observed levels", call. = FALSE)
 keys <- vapply(parts, function(p) as.character(p$metadata$partition$key[[group]]), "")
 col <- prepared$data[[group]]
 if ((is.character(col) || is.factor(col)) && any(!nzchar(as.character(col))))
  stop("VI_DISPLAY: group values must be present on every supplied row", call. = FALSE)
 if (is.character(col) || is.factor(col)) {
  order_levels <- .vi_category_levels(col, "group")
  order_levels <- order_levels[order_levels %in% keys]
  parts <- parts[match(order_levels, keys)]
  keys <- as.character(order_levels)
 }
 ids <- if (!is.null(spec$extra$ids)) spec$extra$ids else .vi_group_ids(keys)
 fn <- sys.function(-1L)
 supplied <- setdiff(names(match.call(definition = fn, call = sys.call(-1L))),
  c("", "display", "group", "dt", "data", "XVar", "YVar", "x", "y", "title"))
 base <- parent$title
 charts <- lapply(seq_along(parts), function(i) {
  level <- keys[[i]]
  title <- if (is.character(base) && length(base) == 1L && !is.na(base) && nzchar(base) && !identical(base, level)) paste0(base, " — ", level) else level
  args <- list(dt = parts[[i]]$data, XVar = parent$XVar, YVar = parent$YVar, title = title)
  for (n in supplied) args[[n]] <- parent[[n]]
  do.call(fn, args)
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
  return(vi_sections(stats::setNames(charts, ids), titles = keys, height = height))
 }
 placement <- list(ids = ids, height = if (is.null(extra$height)) "auto" else extra$height)
 for (n in c("columns", "layout", "widths", "breakpoints", "gap", "min_column", "row_height", "aspects"))
  if (!is.null(extra[[n]])) placement[[n]] <- extra[[n]]
 do.call(Display, c(unname(charts), placement))
}
