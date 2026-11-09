# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
lineage_fixture<-function(){
 path<-system.file("examples","analytical-lineage",package="PlotEngine")
 nodes<-fread(file.path(path,"nodes.csv"));links<-fread(file.path(path,"links.csv"));registry<-fread(file.path(path,"frames.csv"))
 metadata<-list(source=list(id="illustrative supplied analytical pipeline snapshots"),limitations="Supplied lineage, stage measurements and scenario states. No source-code inference, estimation, forecast, aggregation or invented intermediate states.",
 units=list(list(ref=vi_ref("duration_seconds"),unit="seconds"),list(ref=vi_ref("memory_mb"),unit="MB")))
 frames<-vi_prepare_frames(nodes,"time","id",scenario="scenario",state_kind="state_kind",frame_registry=registry,metadata=metadata)
 lf<-vi_prepare_frames(links,"time","id",scenario="scenario",state_kind="state_kind",frame_registry=registry)
 groups<-data.table(id=c("pipeline","data","acquire","prepare","analysis","models","evaluate","decision_group","deliver"),
 parent=c(NA,"pipeline","data","data","pipeline","analysis","analysis","pipeline","pipeline"),
 label=c("Analytical system","Data preparation","Sources","Prepared tables","Supplied analysis","Model results","Comparison","Decision","Consumers"))
 process<-vi_process_structure(vi_prepare_relationship_frames(frames,lf,"source","target"),node_type="type",node_label="label",relationship_type="relationship",group="group",groups=groups,
 metadata=list(meaning="Supplied directional dependencies; not inferred from arbitrary source code"))
 controls<-vi_controls(group="lineage-components",connect=FALSE)
 scene<-vi_process_scene(process,x="x",y="y",width="width",height="height",title="Supplied analytical lineage",x_range=c(-150,1240),y_range=c(-100,410),transition=FALSE,controls=controls)
 builders<-list(duration=function(part)vi_selection(vi_bar(part,"label","duration_seconds",title="Supplied stage durations",x_label="Supplied stage",y_label="Seconds",x_rotate=35,y_min=0,y_max=70,legend="none",labels=FALSE,controls=controls),"id"),
 memory=function(part)vi_selection(vi_bar(part,"label","memory_mb",title="Supplied stage memory",x_label="Supplied stage",y_label="MB",x_rotate=35,y_min=0,y_max=450,legend="none",labels=FALSE,controls=controls),"id"))
 list(nodes=nodes,links=links,registry=registry,frames=frames,process=process,scene=scene,builders=builders)
}
