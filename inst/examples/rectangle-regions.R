# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
source(system.file("examples","rectangle-regions","workflow.R",package="PlotEngine"))
chart<-make_rectangle_chart();a<-commandArgs(trailingOnly=TRUE);out<-if(length(a))a[1] else tempdir()
dir.create(out,recursive=TRUE,showWarnings=FALSE)
htmlwidgets::saveWidget(vi_render(chart),file.path(out,"regions.html"),selfcontained=FALSE)
saveRDS(chart,file.path(out,"regions.rds"));stopifnot(identical(chart,readRDS(file.path(out,"regions.rds"))))
