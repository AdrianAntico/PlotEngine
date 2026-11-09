# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public VI. The tables are illustrative hierarchy fixtures.
# Parent links, node ids, labels, and values are the supplied columns.
library(PlotEngine)
args <- commandArgs(trailingOnly = TRUE)
out <- args[[1]]
here <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

read_nodes <- function(file) {
  d <- data.table::fread(file.path(here, file), colClasses = list(character = c("id", "parent", "label"), numeric = "value"))
  d$parent[!nzchar(d$parent)] <- NA_character_
  d$value <- as.numeric(d$value)
  d
}
prepare_nodes <- function(d) {
  vi_prepare_hierarchy(d, roots = d$id[is.na(d$parent)], additive = TRUE, metadata = list(source = list(id = "hierarchy-atlas")))
}
dense_nodes <- function() {
  groups <- paste0("group-", LETTERS[1:8])
  leaves <- unlist(lapply(groups, function(group) paste0(group, "-", 1:6)), use.names = FALSE)
  data.frame(
    id = c("portfolio", groups, leaves),
    parent = c(NA_character_, rep("portfolio", length(groups)), rep(groups, each = 6)),
    label = c("Portfolio", groups, leaves),
    value = c(48, rep(6, length(groups)), rep(1, length(leaves))),
    stringsAsFactors = FALSE
  )
}
paint <- function(build, nodes, theme, title, ...) {
  chart <- build(prepare_nodes(nodes), label = "label", title = title, theme = NULL, ...)
  chart <- vi_design_apply(chart, theme)
  chart$display$height <- 560
  chart
}
shallow <- read_nodes("shallow.csv")
deep <- read_nodes("deep.csv")
unbalanced <- read_nodes("unbalanced.csv")
long <- read_nodes("long.csv")
remainder <- read_nodes("remainder.csv")
roots <- read_nodes("roots.csv")
dense <- dense_nodes()
# Depth 0 is the root. Depth 1 is the visible split, so the explicit colors sit on both.
native_levels <- list(
  list(color = c("#B4532A", "#1C1917", "#78716C", "#44403C")),
  list(color = c("#B4532A", "#1C1917", "#78716C", "#44403C"))
)
plots <- list(
  "treemap-shallow" = paint(vi_treemap, shallow, "studio", "Supplied portfolio values"),
  "sunburst-shallow" = paint(vi_sunburst, shallow, "nocturne", "Supplied portfolio values"),
  "treemap-deep" = paint(vi_treemap, deep, "editorial", "Supplied portfolio, four levels"),
  "sunburst-deep" = paint(vi_sunburst, deep, "aurora", "Supplied portfolio, four levels"),
  "treemap-unbalanced" = paint(vi_treemap, unbalanced, "copper", "Supplied unbalanced values, including a zero"),
  "sunburst-dense" = paint(vi_sunburst, dense, "ink", "Supplied groups of one"),
  "treemap-long" = paint(vi_treemap, long, "studio", "Supplied long labels"),
  "treemap-remainder" = paint(vi_treemap, remainder, "editorial", "Supplied parent above the child sum"),
  "sunburst-roots" = paint(vi_sunburst, roots, "copper", "Supplied east and west roots"),
  "treemap-native" = paint(vi_treemap, shallow, "ink", "Native branch colors", series_options = list(levels = native_levels))
)
opt <- function(chart) if (inherits(chart, "vi_visualization")) vi_plot_option(chart) else chart$option
walk_values <- function(nodes) {
  out <- list()
  step <- function(nodes) {
    if (!is.list(nodes) || !length(nodes)) return()
    named <- !is.null(names(nodes)) && any(names(nodes) %in% c("id", "value", "children"))
    if (named) {
      out[[length(out) + 1L]] <<- nodes$value
      if (is.list(nodes$children)) step(nodes$children)
      return()
    }
    for (node in nodes) step(node)
  }
  step(nodes)
  unlist(out)
}
for (name in names(plots)) {
  path <- file.path(out, paste0(name, ".rds"))
  vi_save(plots[[name]], path)
  opened <- vi_open(path)
  stopifnot(identical(walk_values(opt(plots[[name]])$series[[1]]$data), walk_values(opt(opened)$series[[1]]$data)))
  vi_save(opened, file.path(out, paste0(name, ".html")))
}
shallow_option <- opt(vi_open(file.path(out, "treemap-shallow.rds")))
stopifnot(identical(shallow_option$series[[1]]$data[[1]]$children[[1]]$id, "methods"))
stopifnot(identical(shallow_option$series[[1]]$data[[1]]$children[[1]]$value, 46))
stopifnot(identical(shallow_option$series[[1]]$nodeClick, "zoomToNode"))
stopifnot(identical(shallow_option$series[[1]]$sort, NULL))
stopifnot(isFALSE(shallow_option$aria$decal$show))
stopifnot(!grepl("\\{d\\}", shallow_option$series[[1]]$label$formatter))
stopifnot(identical(shallow_option$series[[1]]$levels[[2]]$itemStyle$borderColor, shallow_option$backgroundColor))
sun_option <- opt(vi_open(file.path(out, "sunburst-shallow.rds")))
stopifnot(identical(sun_option$series[[1]]$nodeClick, "rootToNode"))
stopifnot(identical(sun_option$series[[1]]$data[[1]]$value, 100))
stopifnot(identical(sun_option$series[[1]]$sort, NULL))
zero <- opt(vi_open(file.path(out, "treemap-unbalanced.rds")))
spare <- Filter(function(node) identical(node$id, "spare"), zero$series[[1]]$data[[1]]$children[[1]]$children)[[1]]
stopifnot(identical(spare$value, 0))
native <- opt(vi_open(file.path(out, "treemap-native.rds")))
stopifnot(identical(native$series[[1]]$levels, native_levels))
stopifnot(identical(native$series[[1]]$data[[1]]$children[[2]]$value, 28))
cat("Public R hierarchy create/save/reopen/export; supplied values exact\n")
