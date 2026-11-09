# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
invisible(vi_config(trust = TRUE))
d<-data.frame(t=c(0,0,5,5),id=c("A","B","A","B"),y=c(1+2^-52,-0,6,8))
f<-vi_prepare_frames(d,"t","id",frame_registry=data.frame(t=c(0,2,5)))
build<-function(frame)vi_chart(list(animation=FALSE,title=list(text="Supplied native builder"),
 xAxis=list(type="category",data=as.list(frame$data$id)),yAxis=list(type="value",min=0,max=10),
 tooltip=list(trigger="item",formatter=htmlwidgets::JS("function(p){return p.name+': '+(Object.is(p.value,-0)?'-0':String(p.value));}")),
 series=list(list(id="native-values",type="bar",data=as.list(frame$data$y)))),metadata=frame$metadata)
widget<-vi_evolution(build,f,elementId="native-builder")
args<-commandArgs(trailingOnly=TRUE)
if(length(args))vi_export(widget,args[[1]],title="Native scientific builder lifecycle") else widget
