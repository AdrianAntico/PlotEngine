# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
invisible(vi_config(trust = TRUE))
library(data.table)
hierarchy_fixture<-function(name)fread(system.file("examples","hierarchy-intervals",paste0(name,".csv"),package="PlotEngine"),na.strings="")
hierarchy_interval_views<-function(scenario="Reference",branch="Operations") {
 selected<-scenario;chosen<-branch
 points<-hierarchy_fixture("points")[scenario==selected]
 bounds<-hierarchy_fixture("intervals")[scenario==selected & branch==chosen]
 source<-list(id="illustrative upstream additive point hierarchy",scenario=scenario)
 prepared<-vi_prepare_hierarchy(points,roots="portfolio",additive=TRUE,metadata=list(source=source,scenario=scenario,
  meaning="Area encodes supplied point value only. Separate interval export is always shown in the companion view; no uncertainty removed from a prepared envelope."))
 tree<-vi_treemap(prepared,label="label",title=paste(scenario,"supplied point hierarchy"),options=list(animation=FALSE),
  series_options=list(nodeClick=FALSE,breadcrumb=list(show=FALSE),left=15,right=15,top=110,bottom=30,label=list(fontSize=15,formatter=htmlwidgets::JS("function(p){return p.name?p.name+\"\\n\"+p.value:\"\";}")),upperLabel=list(show=TRUE,height=30,formatter=htmlwidgets::JS("function(p){return p.name?p.name+\": \"+p.value:\"\";}"))))
 tree<-vi_customize(tree,description=paste("Supplied additive point hierarchy.",paste(paste(points$id,points$value),collapse="; "),"Area represents point values only. Supplied intervals are in the companion view."),
  tooltip_formatter=htmlwidgets::JS("function(p){function e(x){return String(x).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}return e(p.data.id)+'<br/>'+e(p.name)+'<br/>Supplied point value: '+e(p.value)+'<br/>Area does not encode uncertainty; see companion intervals.';}"))
 intervals<-vi_forest(bounds,"label","estimate","lower","upper",id="id",kind="supplied uncertainty interval",level=.9,
  title=paste(branch,"supplied intervals"),x_label="Supplied contribution units",xlim=c(0,100),
  metadata=list(source=list(id="separate upstream interval export"),scenario=scenario,branch=branch,units="contribution units",
   note="Both missing endpoints mean interval not supplied. No pooling, additivity calculation, coverage inference or estimation."))
 list(hierarchy=tree,intervals=intervals)
}
