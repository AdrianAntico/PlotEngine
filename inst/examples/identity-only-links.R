# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
d<-data.frame(id=c("A","B","C"),x=1:3,y=c(1,3,2))
build<-function(data,title)vi_selection(vi_scatter(data,"x","y",label_by="id",title=title),"id")
a<-build(d,"Original supplied order")
b<-build(d[c(3,1,2),],"Reordered observations: select the same identity")
charts<-list(vi_render(a),vi_render(b))
# One named argument links identities without positional tooltip/zoom actions.
board<-vi_board(lapply(charts,vi_panel,height="420px"),columns=2,
 link="supplied-identities",link_mode="selection")
tabs<-vi_tabs(charts,titles=c("Original","Reordered"),height="420px",
 link="supplied-identities",link_mode="selection")
sections<-vi_sections(list(Original=charts[[1]],Reordered=charts[[2]]),height="420px",
 link="supplied-identities",link_mode="selection")
args<-commandArgs(trailingOnly=TRUE)
if(length(args))vi_export(if(length(args)>1L)get(args[[2]]) else board,args[[1]],title="Identity selection without positional tooltip links") else board
