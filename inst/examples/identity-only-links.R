library(VisualizationIntelligence)
d<-data.frame(id=c("A","B","C"),x=1:3,y=c(1,3,2))
# Use one declared group, without native positional tooltip/zoom connections.
controls<-vi_controls(group="supplied-identities",connect=FALSE)
build<-function(data,title)vi_selection(vi_scatter(data,"x","y",label_by="id",title=title,controls=controls),"id")
a<-build(d,"Original supplied order")
b<-build(d[c(3,1,2),],"Reordered observations: select the same identity")
board<-vi_board(list(vi_panel(vi_render(a),height="420px"),vi_panel(vi_render(b),height="420px")),columns=2)
args<-commandArgs(trailingOnly=TRUE)
if(length(args))vi_export(board,args[[1]],title="Identity selection without positional tooltip links") else board
