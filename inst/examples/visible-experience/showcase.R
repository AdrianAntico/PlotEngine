# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public API: Rscript showcase.R NEW_OUTPUT_DIRECTORY
library(data.table)
library(PlotEngine)

output <- commandArgs(TRUE)[[1]]
if (dir.exists(output)) stop("Choose a new output directory")
dir.create(output, recursive=TRUE)
sales <- data.table(
  month=c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
  revenue=c(42, 58, 51, 72, 68, 84),
  plan=c(48, 54, 60, 66, 72, 78)
)
# Illustrative supplied values, not estimates or model output.
script <- sub("^--file=", "", grep("^--file=", commandArgs(), value=TRUE)[[1]])
observations <- fread(file.path(dirname(script), "observations.csv"))
points <- data.table(
  input=c(1, 2, 3, 4, 5, 6),
  response=c(42, 58, 51, 72, 68, 84)
)
charts <- list()
performance <- function(design) {
  Bars(
    dt=sales,
    XVar="month",
    YVar="revenue",
    layers=list(vi_series(y="plan", name="Plan")),
    design=design,
    TitleParams=TitleParams(text="Performance, in perspective"),
    y_label="Revenue",
    width=940,
    height=480
  )
}
for (name in names(vi_design_inspect(vi_designs()))) {
  charts[[name]] <- performance(name)
}
charts$native <- vi_render(
  chart=vi_chart(
    option=list(
      title=list(text="Performance, in perspective"),
      tooltip=list(trigger="axis"),
      legend=list(bottom=12),
      dataset=list(dimensions=names(sales), source=as.list(sales)),
      xAxis=list(type="category"),
      yAxis=list(type="value", name="Revenue"),
      series=list(
        list(type="bar", name="revenue", encode=list(x="month", y="revenue")),
        list(type="line", name="Plan", encode=list(x="month", y="plan"))
      )
    ),
    controls=vi_controls(theme="dark")
  ),
  width=940,
  height=480
)
registry <- vi_design_register(
  registry=vi_designs(),
  name="research",
  extends="nocturne",
  settings=list(colors=c("#FFB454", "#67D4BF"), font_size=15)
)
charts$inherited <- Bars(
  dt=sales,
  XVar="month",
  YVar="revenue",
  layers=list(vi_series(y="plan", name="Plan")),
  TitleParams=TitleParams(text="Performance, in perspective"),
  y_label="Revenue",
  design="research",
  registry=registry,
  width=940,
  height=480
)
charts$targeted <- vi_customize(
  chart=charts$inherited,
  native=vi_options(
    `series[1].lineStyle.width`=6,
    `series[1].lineStyle.type`="dashed",
    `series[1].symbolSize`=10
  )
)
vi_design_export(registry=registry, path=file.path(output, "research.json"))
restored_registry <- vi_design_import(path=file.path(output, "research.json"))
# JSON arrays normalize R vectors to lists; compare the portable values and reuse.
stopifnot(identical(vi_design_export(registry=restored_registry), vi_design_export(registry=registry)))
reused <- vi_design_apply(
  chart=charts$inherited,
  design="research",
  registry=restored_registry
)
stopifnot(isTRUE(all.equal(vi_widget(reused)$x$option, vi_widget(charts$inherited)$x$option, tolerance=0)))
stopifnot(!"research" %in% names(vi_design_inspect(vi_designs())))
charts[["default-bars"]] <- Bars(
  dt=sales,
  XVar="month",
  YVar="revenue",
  TitleParams=TitleParams(text="Six values. Read them directly."),
  width=940,
  height=480
)
charts[["default-lines"]] <- Lines(
  dt=observations,
  XVar="observation",
  YVar="load",
  TitleParams=TitleParams(text="360 observations. Explore the detail."),
  width=940,
  height=480
)
charts[["default-areas"]] <- Areas(
  dt=observations,
  XVar="observation",
  YVar="load",
  TitleParams=TitleParams(text="A supplied profile, with breathing room."),
  width=940,
  height=480
)
charts[["default-scatter"]] <- Points(
  dt=points,
  XVar="input",
  YVar="response",
  TitleParams=TitleParams(text="Every point remains a supplied observation."),
  width=940,
  height=480
)
charts[["default-mixed"]] <- Bars(
  dt=sales,
  XVar="month",
  YVar="revenue",
  layers=list(vi_series(y="plan", name="Plan")),
  TitleParams=TitleParams(text="Bars and a line, one shared scale."),
  width=940,
  height=480
)
receipts <- list()
for (name in names(charts)) {
  chart <- charts[[name]]
  vi_save(x=chart, file=file.path(output, paste0(name, ".html")))
  vi_save(x=chart, file=file.path(output, paste0(name, ".rds")))
  reopened <- vi_open(file=file.path(output, paste0(name, ".rds")))
  widget <- if (inherits(chart, "htmlwidget")) chart else vi_widget(chart)
  restored <- if (inherits(reopened, "htmlwidget")) reopened else vi_widget(reopened)
  stopifnot(isTRUE(all.equal(widget$x$option, restored$x$option, tolerance=0)))
  receipts[[length(receipts)+1L]] <- list(name=name, option=list(dataset=widget$x$option$dataset))
}
jsonlite::write_json(receipts, file.path(output, "RECEIPTS.json"), auto_unbox=TRUE, null="null", digits=17)
cat("Rendered recipes:", length(receipts), "\n")
