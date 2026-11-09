# Archived demonstration. Not current instructions. Current calls are Discover(), exported constructors, Update(), Display(), World(), Save(), Open(), and Export().
# Rscript entity-evolution.R NEW_EXPORT_DIRECTORY
library(PlotEngine);library(data.table)
registry<-data.table(time=c(0,3,6,9))
observations<-data.table(time=rep(c(0,3,9),each=6),
 entity=rep(rep(c("Model","Review"),each=3),3),
 observation=rep(c("first","second","third"),6),coordinate=rep(1:3,6),
 value=c(1+2^-52,-0,3,4,5,6,2,3,4,7,8,9,4,5,6,10,11,12))
observations<-observations[!(time==3&entity=="Model")]
# Reordered last frame demonstrates key-based selection, not row/series positions.
observations<-rbind(observations[time!=9],observations[time==9&entity=="Review"],observations[time==9&entity=="Model"])
observations[,label:=paste(entity,observation)]
f<-vi_prepare_frames(observations,"time",c("entity","observation"),frame_registry=registry)
nodes<-data.table(time=c(0,0,3,9,9),entity=c("Model","Review","Review","Review","Model"),
 x=c(100,300,300,300,100),y=c(100,100,100,100,100),width=70,height=40,label=c("Model","Review","Review","Review","Model"))
links<-data.table(time=c(0,3,9),id=c("forward","hold","return"),from=c("Model","Review","Review"),to=c("Review","Review","Model"),relationship=c("handoff","wait","feedback"))
pf<-vi_process_structure(vi_prepare_relationship_frames(
 vi_prepare_frames(nodes,"time","entity",frame_registry=registry),
 vi_prepare_frames(links,"time","id",frame_registry=registry),"from","to"),
 node_label="label",relationship_type="relationship")
controls<-vi_controls(group="observed-entities",connect=TRUE)
scene<-vi_process_scene(pf,x="x",y="y",width="width",height="height",x_range=c(0,400),y_range=c(0,220),controls=controls,transition=FALSE)
bars<-vi_selection(vi_bar(vi_frame_data(f,1),"observation","value",group="entity",stack=TRUE,
 title="Repeated supplied observations",labels=FALSE,legend="bottom",y_min=0,y_max=20,controls=controls),"entity",scope="entity")
points<-vi_selection(vi_scatter(vi_frame_data(f,1),"coordinate","value",label_by="label",
 tooltip_fields=c("entity","observation","value"),title="Same supplied entities, multiple marks",
 x_min=0,x_max=4,y_min=0,y_max=14,controls=controls),"entity",scope="entity")
board<-vi_board(list(Process=vi_panel(vi_evolution(scene,pf,playback_group="observed-frames",
 elementId="entity-process"),height="380px"),
 Grouped=vi_panel(vi_evolution(bars,f,playback_group="observed-frames",show_controls=FALSE,
 elementId="entity-grouped"),height="380px"),
 Observations=vi_panel(vi_evolution(points,f,playback_group="observed-frames",show_controls=FALSE,
 elementId="entity-points"),height="400px")),columns=1)
a<-commandArgs(trailingOnly=TRUE)
if(length(a))vi_export(board,a[[1]],title="One entity, many observations") else vi_board_html(board)
