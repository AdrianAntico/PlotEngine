# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
transport_fixture<-function() {
 root<-system.file("examples","transport-3d",package="PlotEngine")
 registry<-fread(file.path(root,"frames.csv"))
 prepare<-function(name,keys)vi_prepare_frames(fread(file.path(root,paste0(name,".csv"))),frame="time",keys=keys,scenario="scenario",state_kind="state_kind",frame_registry=registry,
  metadata=list(source=list(id=paste("illustrative supplied",name,"snapshots")),units=lapply(if(name=="vectors")c("x","y","z","xe","ye","ze") else c("x","y","z"),function(n)list(ref=vi_ref(n),unit="supplied spatial unit")),
   limitations="No velocity calculation, trajectory integration, nearest-state substitution or intermediate analytical states."))
 frames<-list(vectors=prepare("vectors","id"),paths=prepare("paths",c("id","vertex")),particles=prepare("particles","id"))
 common<-list(grid3D=list(viewControl=list(distance=270)),legend=list(top=40))
 meta<-function(f){m<-f$metadata;m$state_kinds<-as.list(f$data$state_kind);m}
 builders<-list(
 vectors=function(f)vi_vectors_3d(f$data,"x","y","z","xe","ye","ze",id="id",title="Supplied vector endpoints",xlim=c(-1.5,1.7),ylim=c(-1.5,1.8),zlim=c(0,2),metadata=meta(f),native=common),
 paths=function(f)vi_path_3d(f$data,"x","y","z",path="id",title="Supplied trajectory vertices",xlim=c(-1.5,1.7),ylim=c(-1.5,1.8),zlim=c(0,2),metadata=meta(f),native=common),
 particles=function(f)vi_points_3d(f$data,"x","y","z",id="id",title="Exact supplied particle states",point_size=12,xlim=c(-1.5,1.7),ylim=c(-1.5,1.8),zlim=c(0,2),metadata=meta(f),native=common))
 list(frames=frames,builders=builders)
}
