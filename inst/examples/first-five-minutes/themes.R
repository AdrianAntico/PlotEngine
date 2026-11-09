# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript --vanilla themes.R NEW_OUTPUT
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
registry <- vi_designs()
for (name in names(vi_design_inspect(registry))) {
  chart <- Bars(
    dt=sales,
    XVar="month",
    YVar=c("revenue", "plan"),
    TitleParams=TitleParams(text="A clearer view of performance"),
    y_label="Revenue",
    design=name,
    height=480
  )
  vi_save(chart, file.path(output, paste0(name, ".html")))
  vi_save(chart, file.path(output, paste0(name, ".rds")))
}
registry <- vi_design_register(
  registry=registry,
  name="research",
  extends="nocturne",
  settings=list(colors=c("#FFB454", "#67D4BF"), font_size=15)
)
chart <- Bars(
  dt=sales,
  XVar="month",
  YVar="revenue",
  TitleParams=TitleParams(text="Research, your way"),
  design="research",
  registry=registry,
  native=vi_options(`series[0].itemStyle.borderRadius`=8)
)
vi_save(chart, file.path(output, "research.rds"))
reopened <- vi_open(file.path(output, "research.rds"))
vi_save(vi_customize(reopened, title="Research, reopened"), file.path(output, "research.html"))
print(vi_config_keys("tooltip"))
