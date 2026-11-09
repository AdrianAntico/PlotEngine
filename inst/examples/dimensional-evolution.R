# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Internal native lifecycle regression fixture. Current public programs are in plotengine/.
library(PlotEngine)
d<-data.frame(t=rep(c(0,5,9),each=4),id=rep(LETTERS[1:4],3),x=rep(c(0,1,0,1),3),y=rep(c(0,0,1,1),3),z=rep(c(1+2^-52,-1/Inf,3,4),3))
f<-PlotEngine:::vi_prepare_frames(d,"t","id")
build<-function(frame){
 if(frame$metadata$frame$key$t==5)PlotEngine:::vi_points_3d(frame$data,"x","y","z",title="Supplied 3D coordinates",metadata=frame$metadata)
 else PlotEngine:::vi_scatter(frame$data,"x","z",label_by="id",title="Supplied 2D section",metadata=frame$metadata)
}
# One existing chart/player, including native 2D/GL changes; supplied data only.
w<-PlotEngine:::vi_evolution(build,f,elementId="dimensional-evolution")
args<-commandArgs(trailingOnly=TRUE)
if(length(args))PlotEngine:::vi_export(w,args[[1]],title="One lifecycle across supplied 2D and 3D views") else w
