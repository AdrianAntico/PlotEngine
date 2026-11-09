# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
args<-commandArgs(TRUE);out<-args[1];dir.create(out,recursive=TRUE,showWarnings=FALSE)
d<-data.table::fread(args[2]);d$date<-as.Date(d$date)
first<-d[1:5]
w<-vi_world(d,vi_line(first,"resource","outcome",title="Illustrative nonlinear frontier",x_label="Resource",y_label="Outcome",native=list(animation=FALSE)),
 vi_bar(first,"candidate_id",c("unit_a","unit_b","unit_c"),stack=TRUE,title="Supplied allocations",x_label="Candidate",y_label="Resource",labels=FALSE,legend="bottom",native=list(animation=FALSE)),
 vi_scatter(first,"resource",c("lower","outcome","upper"),title="Illustrative bounds; no coverage claim",x_label="Resource",y_label="Supplied outcome",legend="bottom",native=list(animation=FALSE)),
 caption="Illustrative fixture: NOT optimizer output\nBounds have no probability or coverage claim",time="date",keys="candidate_id",scenario=c("cadence","policy"),interval=700,height=660,
 metadata=list(fixture="ILLUSTRATIVE_NOT_OPTIMIZER_OUTPUT",interval_description="authored illustrative bounds; no coverage probability"))
vi_save(w,file.path(out,"world.rds"));vi_save(w,file.path(out,"world.html"))
reopened<-vi_open(file.path(out,"world.rds"));changed<-data.table::copy(d)
changed[cadence=="monthly"&policy=="restricted"&date==as.Date("2028-04-01")&candidate_id=="choice-3",outcome:=8.25]
revised<-vi_evolution(vi_customize(reopened,background="#f8fafc"),changed,interval=400)
revised<-vi_edit_view(revised,1L,title="Edited illustrative frontier")
vi_save(revised,file.path(out,"revised.rds"));vi_save(revised,file.path(out,"revised.html"))
stopifnot(isTRUE(all.equal(vi_open(file.path(out,"revised.rds")),revised,tolerance=0)),d$outcome[which(d$cadence=="monthly"&d$policy=="restricted"&d$date==as.Date("2028-04-01")&d$candidate_id=="choice-3")]==8.2)
