# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
d<-data.table(t=rep(c(0,5),each=3),entity=rep(c("A","B","C"),2),x=rep(1:3,2),value=c(1+2^-52,-1/Inf,4,3,7,2))
registry<-data.frame(t=c(0,2,5))
f<-vi_prepare_frames(d,"t","entity",frame_registry=registry,metadata=list(source=list(id="supplied-workspace-values")))
g<-vi_prepare_frames(d[c(3,1,2,6,4,5)],"t","entity",frame_registry=registry,metadata=list(source=list(id="same-supplied-entities-reordered")))
bar<-function(frame)vi_selection(vi_bar(frame,"entity","value",labels=FALSE,title="Supplied entity values",y_min=0,y_max=9),"entity")
points<-function(frame)vi_selection(vi_scatter(frame,"x","value",label_by="entity",title="Supplied coordinates",y_min=0,y_max=9),"entity")
player<-function(build,frames,id,controls=FALSE)vi_evolution(build,frames,playback_group="workspace-time",show_controls=controls,elementId=id)
overview<-vi_board(list(vi_panel(player(bar,f,"workspace-bars",TRUE),height="430px"),
 vi_panel(player(points,g,"workspace-points"),height="430px")),columns=2)
details<-vi_sections(list(History=player(points,f,"workspace-history"),Inspection=player(bar,g,"workspace-detail")),height="330px")
workspace<-vi_tabs(list(Overview=overview,Details=details),link="workspace-entities",link_mode="selection",label="Supplied analytical workspace")
args<-commandArgs(trailingOnly=TRUE)
if(length(args))vi_export(workspace,args[[1]],title="One analytical workspace across boards and sections") else workspace
