# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript uncertainty-fan.R [OUTPUT_DIRECTORY]
library(PlotEngine)
library(data.table)
fixtures<-system.file("examples","uncertainty-fan",package="PlotEngine")
summary<-fread(file.path(fixtures,"summary.csv"));paths<-fread(file.path(fixtures,"paths.csv"))
make_views<-function(scenario="baseline",show="both") {
 selected_scenario<-scenario
 d<-summary[summary$scenario==selected_scenario];p<-paths[paths$scenario==selected_scenario]
 interval<-function(id,lo,hi,level)list(id=id,target=vi_ref("estimate"),lower=vi_ref(lo),upper=vi_ref(hi),kind="prediction",level=level)
 meta<-list(source=list(id="illustrative supplied scenario results"),scenario=scenario,state_kind="supplied_simulated",
  limitations="Illustrative supplied results; no estimation, calibration or future-state inference by VI",
  units=lapply(c("estimate","lower90","upper90","lower50","upper50"),function(n)list(ref=vi_ref(n),unit="units")),
  uncertainty=list(interval("outer","lower90","upper90",.9),interval("central","lower50","upper50",.5)))
 ids<-if(show=="both")c("outer","central") else "central"
 fan<-vi_interval_fan(d,"time","estimate",ids,title="Supplied predictive intervals",palette=c("#64748b","#2563eb"),metadata=meta,
  native=list(xAxis=list(name="Supplied time (days)",min=0,max=9),yAxis=list(min=0,max=45)))
 trajectories<-vi_line(p,"time","value",group="draw",title="Supplied simulation trajectories",x_label="Supplied time (days)",y_label="Supplied value (units)",
  x_min=0,x_max=9,y_min=0,y_max=45,metadata=list(source=list(id="illustrative upstream simulated paths"),scenario=scenario,state_kind="supplied_simulated",
  limitations="Three supplied paths; not a Monte Carlo estimate or the source of displayed interval endpoints"))
 list(fan=fan,trajectories=trajectories)
}
a<-commandArgs(trailingOnly=TRUE);out<-if(length(a))a[1] else "uncertainty-output"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
views<-make_views();htmltools::save_html(vi_board_html(vi_board(views,columns=1)),file.path(out,"fan.html"))
saveRDS(views,file.path(out,"fan.rds"));stopifnot(isTRUE(all.equal(views,readRDS(file.path(out,"fan.rds")))))
