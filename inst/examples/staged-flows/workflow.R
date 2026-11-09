# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
invisible(vi_config(trust = TRUE))
library(data.table)
flow_fixture<-function(name)fread(system.file("examples","staged-flows",paste0(name,".csv"),package="PlotEngine"))
staged_flow_views<-function(scenario="Reference",stage="Outcome") {
 selected<-scenario;chosen<-stage;n<-flow_fixture("nodes");l<-flow_fixture("flows")[scenario==selected]
 m<-list(source=list(id="illustrative upstream staged cohort-flow export"),scenario=scenario,
  flow_ids=l$flow_id,node_ids=n$id,unit="supplied count",limitations="No flow estimation, normalization, balancing, conservation verification or outcome prediction. Stage populations are separately supplied.")
 network<-vi_prepare_network(n,l,metadata=m)
 flow<-vi_sankey(network,weight="count",label="label",title=paste("Supplied staged flows /",scenario),
  series_options=list(top=110,nodeGap=22,nodeWidth=22,label=list(fontSize=14),lineStyle=list(opacity=.45),
   levels=list(list(depth=0,itemStyle=list(color="#1d4e89")),list(depth=1,itemStyle=list(color="#0e8f7a")),list(depth=2,itemStyle=list(color="#e07a2f")))),
  options=list(animation=FALSE,graphic=list(list(type="text",left="6%",top=85,style=list(text="Intake",fill="#334155",font="bold 13px sans-serif")),list(type="text",left="47%",top=85,style=list(text="Action",fill="#334155",font="bold 13px sans-serif")),list(type="text",right="7%",top=85,style=list(text="Outcome",fill="#334155",font="bold 13px sans-serif")))))
 flow<-vi_customize(flow,tooltip_formatter=htmlwidgets::JS("function(p){function e(x){return String(x).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}var d=p.data;if(d.source!==undefined)return e(d.source)+' to '+e(d.target)+'<br/>Supplied count: '+e(d.value);return e(d.id)+'<br/>'+e(d.name)+'<br/>Node height uses native flow layout; population is supplied separately.';}"))
 description<-paste("Supplied staged flows for",scenario,".",paste(paste(l$source,"to",l$target,":",l$count),collapse="; "),". Population counts are supplied independently; node heights use native flow layout.")
 flow<-vi_customize(flow,description=description)
 p<-flow_fixture("populations")[scenario==selected];rows<-match(n$id[n$stage==chosen],p$id);display<-data.table(label=n$label[n$stage==chosen],count=p$count[rows])
 population<-vi_bar(display,"label","count",title=paste("Supplied",stage,"population"),y_label="Supplied count",y_min=0,y_max=100,
  metadata=c(m,list(stage=stage,population_ids=p$id[rows])))
 list(flow=flow,population=population)
}
