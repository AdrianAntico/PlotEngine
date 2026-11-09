# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public VI. The tables are illustrative relationship fixtures.
# Endpoints, labels, coordinates, and weights are the supplied columns.
library(PlotEngine)
args <- commandArgs(trailingOnly = TRUE)
out <- args[[1]]
here <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

read_table <- function(file, character_cols, numeric_cols = character()) {
  classes <- list(character = character_cols)
  if (length(numeric_cols)) classes$numeric <- numeric_cols
  data.table::fread(file.path(here, file), colClasses = classes)
}
dense_nodes <- function() {
  ids <- sprintf("n%02d", 1:30)
  data.frame(id = ids, label = ids, stringsAsFactors = FALSE)
}
dense_links <- function() {
  ids <- sprintf("n%02d", 1:30)
  data.frame(source = ids[-30], target = ids[-1], stringsAsFactors = FALSE)
}
opt <- function(chart) if (inherits(chart, "vi_visualization")) vi_plot_option(chart) else chart$option
link_values <- function(chart) {
  vapply(opt(chart)$series[[1]]$links, function(z) if (is.null(z$value)) NA_real_ else as.numeric(z$value), numeric(1))
}
node_ids <- function(chart) vapply(opt(chart)$series[[1]]$data, function(z) z$id %||% z$name, "")
`%||%` <- function(x, y) if (is.null(x)) y else x

nodes <- read_table("network-nodes.csv", c("id", "label"))
links <- read_table("network-links.csv", c("source", "target"), "flow")
placed_nodes <- read_table("placed-nodes.csv", c("id", "label"), c("x", "y"))
placed_links <- read_table("placed-links.csv", c("source", "target"), "flow")
long_nodes <- read_table("long-nodes.csv", c("id", "label"), c("x", "y"))
long_links <- read_table("long-links.csv", c("source", "target"), "flow")
flows <- read_table("flows.csv", c("source", "target"), "value")
stages <- read_table("stages.csv", c("source", "target"), "value")
plots <- list(
  "network-circular" = Network(nodes, links, label = "label", weight = "flow", layout = "circular", design = "studio", height = 560, TitleParams = TitleParams(text = "Supplied directed links")),
  "network-placed" = Network(placed_nodes, placed_links, label = "label", x = "x", y = "y", weight = "flow", design = "nocturne", height = 560, TitleParams = TitleParams(text = "Supplied coordinates")),
  "network-long" = Network(long_nodes, long_links, label = "label", x = "x", y = "y", weight = "flow", design = "copper", height = 560, TitleParams = TitleParams(text = "Supplied long labels")),
  "network-dense" = Network(dense_nodes(), dense_links(), label = "label", layout = "circular", design = "ink", height = 560, TitleParams = TitleParams(text = "Supplied ring of thirty nodes")),
  "sankey-flows" = Sankey(flows, design = "editorial", height = 560, TitleParams = TitleParams(text = "Supplied flows, including a zero")),
  "sankey-stages" = Sankey(stages, design = "aurora", height = 560, TitleParams = TitleParams(text = "Supplied flows across stages")),
  "sankey-native" = Sankey(flows, design = "ink", height = 560, TitleParams = TitleParams(text = "Native node color"), native = list(series = list(list(itemStyle = list(color = "#112233")))))
)
for (name in names(plots)) {
  path <- file.path(out, paste0(name, ".rds"))
  vi_save(plots[[name]], path)
  opened <- vi_open(path)
  stopifnot(identical(link_values(plots[[name]]), link_values(opened)))
  vi_save(opened, file.path(out, paste0(name, ".html")))
}
circular <- opt(vi_open(file.path(out, "network-circular.rds")))
stopifnot(identical(link_values(vi_open(file.path(out, "network-circular.rds"))), c(7.25, 2, 0, 4, 3, 1)))
stopifnot(identical(circular$series[[1]]$layout, "circular"))
stopifnot(isTRUE(circular$series[[1]]$circular$rotateLabel))
stopifnot(identical(circular$series[[1]]$edgeSymbol, list("none", "arrow")))
stopifnot(is.null(circular$series[[1]]$links[[3]]$lineStyle))
stopifnot(!isTRUE(all.equal(circular$series[[1]]$links[[1]]$lineStyle$curveness, circular$series[[1]]$links[[2]]$lineStyle$curveness)))
stopifnot(identical(circular$series[[1]]$edgeLabel$formatter, "{c}"))
stopifnot(!identical(circular$series[[1]]$data[[1]]$itemStyle[["color"]], circular$series[[1]]$data[[2]]$itemStyle[["color"]]))
stopifnot(isFALSE(circular$aria$decal$show))
stopifnot(!grepl("centrality|community|probability|conserv", circular$title$subtext, ignore.case = TRUE))
placed <- opt(vi_open(file.path(out, "network-placed.rds")))
stopifnot(identical(placed$series[[1]]$layout, "none"))
stopifnot(identical(placed$series[[1]]$data[[4]]$x, 1040))
stopifnot(identical(placed$series[[1]]$links[[4]]$value, 0))
dense <- opt(vi_open(file.path(out, "network-dense.rds")))
stopifnot(identical(length(dense$series[[1]]$data), 30L))
stopifnot(identical(length(unique(vapply(dense$series[[1]]$data, function(z) z$itemStyle[["color"]], ""))), 1L))
stopifnot(identical(dense$series[[1]]$data[[1]]$symbolSize, 20))
stopifnot(is.null(dense$series[[1]]$edgeLabel))
flows_option <- opt(vi_open(file.path(out, "sankey-flows.rds")))
stopifnot(identical(vapply(flows_option$series[[1]]$data, `[[`, "", "name"), c("Methods", "Field", "Archive", "Hold", "Report")))
stopifnot(identical(link_values(vi_open(file.path(out, "sankey-flows.rds"))), c(12, 9, 7, 4, 0)))
stopifnot(identical(flows_option$series[[1]]$nodeAlign, "left"))
stopifnot(identical(flows_option$series[[1]]$lineStyle$color, "source"))
stages_option <- opt(vi_open(file.path(out, "sankey-stages.rds")))
stopifnot(identical(stages_option$series[[1]]$links[[9]]$value, 0))
native <- opt(vi_open(file.path(out, "sankey-native.rds")))
stopifnot(identical(native$series[[1]]$itemStyle$color, "#112233"))
stopifnot(is.null(native$series[[1]]$data[[1]]$itemStyle[["color"]]))
stopifnot(identical(native$series[[1]]$links[[5]]$value, 0))
cat("Public R network and sankey create/save/reopen/export; supplied endpoints and weights exact\n")
