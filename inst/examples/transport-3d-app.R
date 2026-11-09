# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(shiny)
library(PlotEngine)
source(system.file("examples","transport-3d","workflow.R",package="PlotEngine"))
f<-transport_fixture();i<-vi_frame_index(f$frames$vectors,data.frame(scenario="Observed",time=4))
ui<-fluidPage(h2("Explore supplied 3D transport snapshots"),p("Vectors are supplied endpoint pairs; paths are supplied ordered vertices; points are exact current particle states. They share exact irregular scenario/time keys, not inferred dynamics. Endpoint dots mark vector ends; no analytical arrow or velocity calculation is implied."),
 actionButton("observed","Observed at time 4"),actionButton("intervention","Intervention at time 4"),actionButton("empty","Registered empty time 7"),
 fluidRow(column(6,plotengineOutput("vectors",height="540px")),column(6,plotengineOutput("paths",height="540px"))),
 plotengineOutput("particles",height="540px"),h3("Exact supplied particle records at the selected state"),tableOutput("records"))
server<-function(input,output,session){
 proxies<-lapply(names(f$builders),function(n)vi_proxy(n,session,chart=f$builders[[n]],frames=f$frames[[n]]));names(proxies)<-names(f$builders)
 for(n in names(f$builders))local({name<-n;
 output[[name]]<-renderVisualizationintelligence(vi_evolution(f$builders[[name]],f$frames[[name]],index=i,show_controls=name=="vectors",playback_group="live-transport"))})
 observeEvent(input$observed,vi_seek(proxies$vectors,time=4,scenario="Observed"))
 observeEvent(input$intervention,vi_seek(proxies$vectors,time=4,scenario="Intervention"))
 observeEvent(input$empty,vi_seek(proxies$vectors,time=7))
 output$records<-renderTable({ack<-vi_state(proxies$particles);req(ack$metadata$frame$key);k<-ack$metadata$frame$key;query<-data.frame(scenario=as.character(unlist(k$scenario)),time=as.numeric(unlist(k$time)));vi_frame_data(f$frames$particles,vi_frame_index(f$frames$particles,query))$data})
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 29143L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
