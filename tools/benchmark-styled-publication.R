# Run each invocation in a fresh R process from outside the checkout.
#   Rscript benchmark-styled-publication.R PlotEngine
#   Rscript benchmark-styled-publication.R AutoPlots
args <- commandArgs(TRUE)
pkg <- match.arg(args[1], c("PlotEngine", "AutoPlots"))
clock <- function() as.numeric(Sys.time())
start <- clock()
invisible(loadNamespace(pkg))
import <- clock() - start
start <- clock()
tables <- lapply(seq_len(24), function(i) {
  day <- seq_len(120)
  data.table::data.table(day = day, units = round(40 + i + 8 * sin((day + i) / 9), 2))
})
prepare <- clock() - start
build <- if (pkg == "AutoPlots") {
  function(d) AutoPlots::Plot.Line(dt = d, XVar = "day", YVar = "units",
      Title = "Units by day", Title.XAxis = "day", Title.YAxis = "units",
      Height = "460px", Smooth = FALSE, MouseScroll = TRUE)
} else {
  function(d) PlotEngine::Lines(d, x = "day", y = "units",
      TitleParams = PlotEngine::TitleParams(text = "Units by day"),
      LabelParams = PlotEngine::LabelParams(show = FALSE))
}
start <- clock()
first <- build(tables[[1]])
one <- clock() - start
start <- clock()
charts <- c(list(first), lapply(tables[-1], build))
rest <- clock() - start
start <- clock()
widgets <- if (pkg == "PlotEngine") lapply(charts, PlotEngine:::vi_widget) else charts
markup <- lapply(widgets, function(w) htmltools::renderTags(w)$html)
html <- clock() - start
stopifnot(length(markup) == 24L, all(lengths(markup) == 1L))
cat(jsonlite::toJSON(list(pkg = pkg, version = as.character(packageVersion(pkg)),
    import = import, prepare_input = prepare, first = one, next23 = rest,
    construct = one + rest, html = html, total = one + rest + html,
    blank_to_html = import + prepare + one + rest + html),
    auto_unbox = TRUE, digits = 6), "\n")
