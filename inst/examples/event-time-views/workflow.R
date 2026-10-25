library(VisualizationIntelligence)
library(data.table)
make_event_views<-function(cohort="standard",function_name="survival"){
 all<-fread(system.file("examples","event-time-views","results.csv",package="VisualizationIntelligence"))
 selected_cohort<-cohort;selected_function<-function_name
 d<-all[all$cohort==selected_cohort & all[["function"]]==selected_function]
 m<-list(source=list(id="illustrative supplied competing-event results"),cohort=cohort,function_name=function_name,
  limitations="Synthetic supplied results, not clinical guidance; intervals are pointwise, not a simultaneous band",
  uncertainty=list(list(id="pointwise",target=vi_ref("value"),lower=vi_ref("lower"),upper=vi_ref("upper"),kind="confidence",level=.95)))
 vi_event_time_views(vi_prepare_data(d,m),"time","value","at_risk","pointwise",
  title=paste("Supplied",function_name,"—",cohort),value_label="Supplied probability",
  native=list(xAxis=list(name="Time (months)",min=0,max=14),yAxis=list(min=0,max=1)))
}
