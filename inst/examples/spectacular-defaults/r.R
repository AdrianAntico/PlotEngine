# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
args <- commandArgs(trailingOnly=TRUE)
base <- system.file("examples/spectacular-defaults",package="PlotEngine")
out <- if(length(args))args[[1L]] else "spectacular-r-output"
dir.create(out,showWarnings=FALSE)
sales <- data.table::fread(file.path(base,"sales.csv"))
units <- data.table::fread(file.path(base,"points.csv"))
for (theme in names(vi_designs()$entries)) {
  bars <- Bars(
    data=sales,
    x="month",
    y="revenue",
    theme=theme,
    TitleParams=TitleParams(text="Revenue and supplied plan"),
    height=350
  )
  points <- Points(
    data=units,
    x="cost",
    y="value",
    theme=theme,
    TitleParams=TitleParams(text="Trade-offs across supplied units"),
    height=350
  )
  experience <- Display(
    bars,
    points,
    columns=2,
    height=350
  )
  vi_save(experience,file.path(out,paste0(theme,".html")))
  vi_save(experience,file.path(out,paste0(theme,".rds")))
}
states <- data.table::fread(file.path(base,"supplied-probability.csv"))
density <- Areas(
  data=states,
  x="quantile",
  y="density",
  theme="nocturne",
  TitleParams=TitleParams(text="Assumed normal density")
)
mass <- Lines(
  data=states,
  x="quantile",
  y="cumulative",
  theme="nocturne",
  TitleParams=TitleParams(text="Distribution mass, not confidence")
)
world <- vi_world(
  data=states,
  density,
  mass,
  time="location",
  keys="level",
  scenario="spread",
  height=350
)
vi_save(world,file.path(out,"world.html"))
vi_save(world,file.path(out,"world.rds"))
