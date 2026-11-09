# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript transition-system.R OUTPUT_DIRECTORY
# Illustrative supplied fixture: no scientific calculation occurs in VI.
library(PlotEngine)
library(data.table)
fixtures <- system.file("examples","transition-system",package="PlotEngine")
states <- fread(file.path(fixtures,"states.csv"))
transitions <- fread(file.path(fixtures,"transitions.csv"))
holding <- fread(file.path(fixtures,"holding.csv"))
populations <- fread(file.path(fixtures,"populations.csv"))
make_views <- function(state, branch) vi_transition_views(states,
 transitions[scenario==branch],holding[scenario==branch],populations[scenario==branch],
 focus=state,value_label=paste("Supplied interval probability /",branch),
 holding_label="Supplied density",time_label="Elapsed days",value_limits=c(0,1),
 metadata=list(source=list(id="illustrative upstream transition-system export"),
 scenario=branch,state_kind="supplied_simulation",note="No estimates or future states calculated by VI"))
a<-commandArgs(trailingOnly=TRUE);out<-if(length(a))a[1] else "transition-system-output"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
v<-make_views(states$id[1],"baseline")
htmltools::save_html(vi_board_html(vi_board(v,columns=2)),file.path(out,"transition-system.html"))
saveRDS(v,file.path(out,"transition-system.rds"))
stopifnot(isTRUE(all.equal(v,readRDS(file.path(out,"transition-system.rds")))))
