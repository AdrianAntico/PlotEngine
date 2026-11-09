# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
make_event_views<-function(cohort="standard",function_name="survival"){
 all<-fread(system.file("examples","event-time-views","results.csv",package="PlotEngine"))
 selected_cohort<-cohort;selected_function<-function_name
 d<-all[all$cohort==selected_cohort & all[["function"]]==selected_function]
 m<-list(source=list(id="illustrative supplied competing-event results"),cohort=cohort,function_name=function_name,
  limitations="Synthetic supplied results, not clinical guidance; intervals are pointwise, not a simultaneous band",
  uncertainty=list(list(id="pointwise",target=vi_ref("value"),lower=vi_ref("lower"),upper=vi_ref("upper"),kind="confidence",level=.95)))
 vi_event_time_views(d,"time","value","at_risk","pointwise",
  metadata=m,title=paste("Supplied",function_name,"—",cohort),value_label="Supplied probability",
  native=list(xAxis=list(name="Time (months)",min=0,max=14),yAxis=list(min=0,max=1)))
}
