# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Fresh process: reopen a saved transition board, change its theme, keep the supplied weights.
# The saved board contains the package's label and tooltip formatters. A later
# theme change authorizes that existing JavaScript; it does not rebuild the states.
library(PlotEngine)
invisible(vi_config(trust = TRUE))
args <- commandArgs(trailingOnly = TRUE)
src <- args[[1]]
out <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
board <- vi_open(file.path(src, "states-studio.rds"))
cell_value <- function(opt, name) {
  cells <- opt$series[[1]]$data
  hit <- cells[[which(vapply(cells, function(z) identical(z$name, name), logical(1)))]]
  hit$value[[3]]
}
link_values <- function(opt) vapply(opt$series[[1]]$links, function(z) z$value, numeric(1))
before_mat <- board$panels[[1]]$widget$x$option
before_net <- board$panels[[2]]$widget$x$option
before_cells <- c(cell_value(before_mat, "Intake -> Review"), cell_value(before_mat, "Review -> Hold"), cell_value(before_mat, "Intake -> Intake"))
before_links <- link_values(before_net)
before_paper <- before_net$backgroundColor
edited <- vi_customize(board, theme = "aurora")
mat <- edited$panels[[1]]$widget$x$option
net <- edited$panels[[2]]$widget$x$option
stopifnot(identical(c(cell_value(mat, "Intake -> Review"), cell_value(mat, "Review -> Hold"), cell_value(mat, "Intake -> Intake")), before_cells))
stopifnot(identical(link_values(net), before_links))
stopifnot(identical(before_links[[2]], 0))
stopifnot(identical(before_cells[[3]], 2))
stopifnot(identical(net$series[[1]]$data[[1]]$symbolSize, 40))
stopifnot(identical(net$series[[1]]$data[[2]]$symbolSize, 26))
stopifnot(identical(length(net$series[[1]]$links), 4L))
stopifnot(!identical(tolower(net$backgroundColor), tolower(before_paper)))
stopifnot(identical(net$series[[1]]$edgeLabel$backgroundColor, net$backgroundColor))
stopifnot(identical(net$series[[1]]$links[[2]]$name, "Review -> Hold"))
vi_save(edited, file.path(out, "states-reopened.rds"))
again <- vi_open(file.path(out, "states-reopened.rds"))
stopifnot(identical(link_values(again$panels[[2]]$widget$x$option), before_links))
vi_save(again, file.path(out, "states-reopened.html"))
cat("reopened transition board on aurora\n")
