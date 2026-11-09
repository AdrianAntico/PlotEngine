# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public VI. The tables are illustrative coordinate fixtures.
# Each axis prints one supplied variable on that variable's own range.
library(PlotEngine)
args <- commandArgs(trailingOnly = TRUE)
out <- args[[1]]
here <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

read_table <- function(file, character_cols, numeric_cols) {
  data.table::fread(file.path(here, file), colClasses = list(character = character_cols, numeric = numeric_cols))
}
save_open <- function(chart, name) {
  path <- file.path(out, paste0(name, ".rds"))
  vi_save(chart, path)
  opened <- vi_open(path)
  vi_save(opened, file.path(out, paste0(name, ".html")))
  opened
}
column <- function(chart, name) chart$option$dataset[[1]]$source[[name]]

small <- read_table("small.csv", "id", c("alpha", "beta", "gamma"))
cohorts <- read_table("cohorts.csv", c("id", "cohort"), c("mass", "speed", "cost"))
ranges <- read_table("ranges.csv", "id", c("share", "count", "delta"))
flat <- read_table("flat.csv", "id", c("level", "score"))
long <- read_table("long.csv", "id", c("pressure", "notes", "desk"))
many <- read_table("many.csv", "id", c("a", "b", "c", "d", "e"))

charts <- list(
  "small-studio" = Parallel(small, c("alpha", "beta", "gamma"), id = "id", TitleParams = TitleParams(text = "Supplied coordinates"), design = "studio", height = 560),
  "cohorts-copper" = Parallel(cohorts, c("mass", "speed", "cost"), id = "id", group = "cohort", TitleParams = TitleParams(text = "Supplied cohorts"), design = "copper", height = 560),
  "long-editorial" = Parallel(long, c("pressure", "notes", "desk"), id = "id", TitleParams = TitleParams(text = "Supplied long axis names"), labels = c("North Atlantic winter station", "Coastal archive notebook", "Quarterly holding desk"), design = "editorial", height = 560),
  "ranges-aurora" = Parallel(ranges, c("share", "count", "delta"), id = "id", TitleParams = TitleParams(text = "Supplied independent ranges"), design = "aurora", height = 560),
  "many-ink" = Parallel(many, c("a", "b", "c", "d", "e"), id = "id", TitleParams = TitleParams(text = "Supplied dense coordinates"), design = "ink", height = 560),
  "flat-nocturne" = Parallel(flat, c("level", "score"), id = "id", TitleParams = TitleParams(text = "Supplied repeated coordinate"), design = "nocturne", height = 560)
)
opened <- lapply(names(charts), function(name) save_open(charts[[name]], name))
names(opened) <- names(charts)

studio <- opened[["small-studio"]]
stopifnot(identical(studio$display$height, 560))
stopifnot(identical(column(studio, "alpha"), small$alpha))
stopifnot(identical(column(studio, "beta"), small$beta))
stopifnot(identical(column(studio, "gamma"), small$gamma))
stopifnot(identical(column(studio, "alpha")[[1]], 0))
stopifnot(is.null(studio$option$parallelAxis[[1]]$min))
stopifnot(is.null(studio$option$parallelAxis[[1]]$max))
stopifnot(identical(studio$option$parallelAxis[[1]]$scale, TRUE))
stopifnot(is.null(vi_parallel(small, c("alpha", "beta", "gamma"), id = "id")$option$parallelAxis[[1]]$scale))
stopifnot(identical(studio$option$parallelAxis[[1]]$name, "alpha"))
stopifnot(identical(studio$option$series[[1]]$lineStyle$width, 2.25))
stopifnot(identical(studio$option$series[[1]]$lineStyle$opacity, 0.9))
stopifnot(!isTRUE(studio$option$series[[1]]$smooth))
stopifnot(identical(studio$option$legend$show, FALSE))
stopifnot(identical(studio$option$title$subtext, "Each axis keeps its supplied range"))
stopifnot(identical(studio$metadata$ensemble$scaling, "native display axes only; no numerical normalization"))
stopifnot(!grepl("normal|mean|correlation|probability", studio$option$title$subtext, ignore.case = TRUE))

copper <- opened[["cohorts-copper"]]
stopifnot(identical(vapply(copper$option$series, function(s) s$name, ""), c("North", "South")))
stopifnot(identical(column(copper, "cost"), cohorts$cost))
stopifnot(identical(column(copper, "cost")[[5]], 0))
stopifnot(identical(copper$option$legend$show, TRUE))
stopifnot(is.null(copper$option$series[[1]]$lineStyle$color))
stopifnot(identical(vapply(copper$option$series, function(s) s$lineStyle$width, numeric(1)), c(2.25, 2.25)))

editorial <- opened[["long-editorial"]]
stopifnot(identical(editorial$option$parallelAxis[[1]]$name, "North Atlantic winter station"))
stopifnot(identical(editorial$option$parallelAxis[[1]]$nameTextStyle$overflow, "break"))
stopifnot(identical(editorial$option$parallel$top, 126))
stopifnot(editorial$option$parallel$left >= 132)
stopifnot(identical(editorial$option$media[[1]]$option$legend$show, FALSE))
stopifnot(identical(editorial$option$media[[1]]$option$parallelAxis[[1]]$nameLocation, "start"))
stopifnot(identical(gsub("\n", " ", editorial$option$media[[1]]$option$parallelAxis[[1]]$name, fixed = TRUE), "North Atlantic winter station"))
stopifnot(grepl("\n", editorial$option$media[[1]]$option$parallelAxis[[1]]$name, fixed = TRUE))
stopifnot(identical(column(editorial, "notes")[[2]], 0))

aurora <- opened[["ranges-aurora"]]
stopifnot(identical(column(aurora, "share"), ranges$share))
stopifnot(identical(column(aurora, "count"), ranges$count))
stopifnot(identical(column(aurora, "delta"), ranges$delta))
stopifnot(identical(column(aurora, "share")[[1]], 0))
stopifnot(identical(column(aurora, "delta")[[2]], 0))
stopifnot(identical(column(aurora, "count")[[3]], 2500))
stopifnot(is.null(aurora$option$parallelAxis[[2]]$min))

ink <- opened[["many-ink"]]
stopifnot(identical(length(column(ink, "a")), 40L))
stopifnot(identical(column(ink, "a"), many$a))
stopifnot(identical(column(ink, "c"), many$c))
stopifnot(identical(ink$option$series[[1]]$lineStyle$width, 1.2))
stopifnot(identical(ink$option$series[[1]]$lineStyle$opacity, 0.4))
stopifnot(any(column(ink, "c") == 0))

night <- opened[["flat-nocturne"]]
stopifnot(identical(column(night, "level"), c(2, 2, 2, 2)))
stopifnot(identical(column(night, "score"), flat$score))
stopifnot(identical(column(night, "score")[[3]], 0))
stopifnot(is.null(night$option$parallelAxis[[1]]$min))

cat("Public R parallel coordinates create/save/reopen/export; supplied coordinates exact\n")
