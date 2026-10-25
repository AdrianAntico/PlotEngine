library(VisualizationIntelligence)
d<-data.frame(t=rep(c(0,5,9),each=4),id=rep(LETTERS[1:4],3),x=rep(c(0,1,0,1),3),y=rep(c(0,0,1,1),3),z=rep(c(1+2^-52,-1/Inf,3,4),3))
f<-vi_prepare_frames(d,"t","id")
build<-function(frame){
 if(frame$metadata$frame$key$t==5)vi_points_3d(frame$data,"x","y","z",title="Supplied 3D coordinates",metadata=frame$metadata)
 else vi_scatter(frame$data,"x","z",label_by="id",title="Supplied 2D section",metadata=frame$metadata)
}
# One existing chart/player, including native 2D/GL changes; supplied data only.
w<-vi_evolution(build,f,elementId="dimensional-evolution")
args<-commandArgs(trailingOnly=TRUE)
if(length(args))vi_export(w,args[[1]],title="One lifecycle across supplied 2D and 3D views") else w
