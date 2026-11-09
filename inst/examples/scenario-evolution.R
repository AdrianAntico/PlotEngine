# Archived demonstration. Not current instructions. Current calls are Discover(), exported constructors, Update(), Display(), World(), Save(), Open(), and Export().
# Runnable installed-package example. Optional argument: NEW export directory.
library(PlotEngine)
library(data.table)
registry <- data.table(scenario=c(rep("Baseline",4),rep("Stress",3)),
                       time=c(0,.25,2,7.5,0,.25,7.5))
nodes <- data.table(scenario=c(rep("Baseline",6),rep("Stress",6)),
 time=c(0,0,.25,.25,7.5,7.5,0,0,.25,.25,7.5,7.5),
 id=rep(c("Model","Review"),6),label=rep(c("Model state","Review state"),6),
 group=rep(c("inner","outer"),6),x=rep(c(100,300),6),
 y=c(200,200,220,180,250,150,200,200,260,140,290,110),
 width=70,height=40,estimate=c(1+2^-52,-0,2,4,6,8,1,2,4,5,9,12))
links <- nodes[id=="Model",.(scenario,time,id=paste0("flow-",seq_len(.N)),
 from="Model",to="Review",relationship="supplied flow")]
f <- vi_prepare_frames(nodes,"time","id",scenario="scenario",frame_registry=registry)
lf <- vi_prepare_frames(links,"time","id",scenario="scenario",frame_registry=registry)
process <- vi_process_structure(vi_prepare_relationship_frames(f,lf,"from","to"),
 node_label="label",relationship_type="relationship",group="group",
 groups=data.table(id=c("outer","inner"),parent=c(NA,"outer"),label=c("Review cycle","Model")))
controls <- vi_controls(group="scenario-entities",connect=TRUE)
scene <- vi_process_scene(process,x="x",y="y",width="width",height="height",
 x_range=c(-20,420),y_range=c(0,400),transition=FALSE,controls=controls)
points <- vi_selection(vi_scatter(vi_frame_data(f,1),"x","estimate",label_by="label",
 tooltip_fields=c("label","estimate"),title="Supplied state-space",x_label="Position",
 y_label="Supplied estimate",x_max=380,y_max=14,controls=controls),"id")
board <- vi_board(list(Process=vi_panel(vi_evolution(scene,process,playback_group="scenario-demo",
 elementId="scenario-process"),height="500px"),
 State=vi_panel(vi_evolution(points,f,playback_group="scenario-demo",
 elementId="scenario-values"),height="500px")),columns=2)
args<-commandArgs(trailingOnly=TRUE)
if(length(args)) vi_export(board,args[[1]],title="Supplied scenarios through time") else vi_board_html(board)
