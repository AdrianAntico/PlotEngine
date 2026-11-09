# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
source(system.file("examples","event-time-views","workflow.R",package="PlotEngine"))
views<-make_event_views()
a<-commandArgs(trailingOnly=TRUE);out<-if(length(a))a[1] else tempdir()
dir.create(out,recursive=TRUE,showWarnings=FALSE)
htmltools::save_html(vi_board_html(vi_board(views,columns=1)),file.path(out,"event-time.html"))
saveRDS(views,file.path(out,"event-time.rds"))
stopifnot(identical(readRDS(file.path(out,"event-time.rds")),views))
