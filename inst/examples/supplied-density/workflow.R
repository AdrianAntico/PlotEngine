# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Supplied profiles; no estimation or normalization.
library(PlotEngine)
library(data.table)
density_input<-function(scenario="reference") {
 all<-fread(system.file("examples","supplied-density","ordinates.csv",package="PlotEngine"))
 selected<-scenario;d<-if(is.null(selected))all else all[all$scenario==selected]
 list(data=d,metadata=list(source=list(id="illustrative upstream density profiles"),
  scenario=if(is.null(scenario))"all supplied scenarios" else scenario,
  limitations="Literal supplied ordinates; no fitting, normalization, posterior computation or model ranking by VI"))
}
density_draw<-function(data,metadata=list())vi_area(data,"x","density",group="profile",opacity=.25,show_symbol=TRUE,
 title="Supplied density ordinates",x_label="Supplied parameter coordinate",y_label="Supplied density",
 x_min=-3,x_max=3,y_min=0,y_max=.45,legend="none",metadata=metadata)
density_chart<-function(scenario="reference"){
 input<-density_input(scenario);density_draw(input$data,input$metadata)
}
density_board<-function(scenario="reference"){
 input<-density_input(scenario)
 by<-if(is.null(scenario))c("scenario","profile") else "profile"
 prepared<-vi_data_snapshot(input$data,input$metadata)
 parts<-vi_partition_series(prepared,by,retain_groups=TRUE)
 Display(lapply(parts,density_draw),columns=if(is.null(scenario))3L else 1L,height="440px")
}
