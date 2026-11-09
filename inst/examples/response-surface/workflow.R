# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
response_input<-function(scenario="baseline") {
 all<-fread(system.file("examples","response-surface","cells.csv",package="PlotEngine"))
 selected<-scenario;d<-all[all$scenario==selected]
 if(!nrow(d))stop("Select one supplied scenario",call.=FALSE)
 list(data=d,metadata=list(source=list(id="illustrative supplied intervention results"),scenario=scenario,
 state_kind="simulated",units=list(list(ref=vi_ref("exposure"),unit="supplied exposure units"),list(ref=vi_ref("duration"),unit="days"),list(ref=vi_ref("elasticity"),unit="dimensionless")),
 limitations="Supplied elasticity values, not derivatives estimated by VI. Mesh faces and connecting lines are visual interpolation; no additional analytical observations are supplied."))
}
response_views<-function(scenario="baseline",at_x=1,at_y=2) {
 input<-response_input(scenario);d<-input$data;m<-input$metadata
 sections<-vi_surface_views(d,"exposure","duration","elasticity",x_values=0:3,y_values=c(0,2,4,6),at_x=at_x,at_y=at_y,
 x_label="Supplied exposure",y_label="Supplied duration (days)",value_label="Supplied elasticity",domain=c(-1,1.2),palette=c("#2563eb","#f8fafc","#dc2626"),metadata=m)
 spatial<-vi_surface_3d(d,"exposure","duration","elasticity",title="Supplied response surface",x_label="Exposure",y_label="Duration (days)",z_label="Elasticity",
 xlim=c(0,3),ylim=c(0,6),zlim=c(-1,1.2),native=list(grid3D=list(viewControl=list(distance=280)),visualMap=list(min=-1,max=1.2,text=c("1.2","-1"),inRange=list(color=c("#2563eb","#f8fafc","#dc2626")))),metadata=m)
 c(list(spatial=spatial),sections)
}
