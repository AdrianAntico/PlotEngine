# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript analytical-lineage-app.R [PORT]
library(shiny)
library(PlotEngine)
source(system.file("examples","analytical-lineage","workflow.R",package="PlotEngine"))
f<-lineage_fixture();initial<-vi_frame_index(f$frames,data.frame(scenario="observed",time=8))
ui<-fluidPage(h2("Explore supplied analytical lineage"),
 p("These are supplied pipeline snapshots and stage measurements. Observed and supplied simulated scenarios stay distinct. Time 12 is explicitly registered empty. Directions and groups are supplied semantics; the display infers no dependencies or future states."),
 actionButton("observed","Observed completed pipeline"),actionButton("candidate","Candidate completed pipeline"),actionButton("empty","Registered empty state"),
 selectInput("component","Inspect supplied component",unique(f$nodes$id),selected="model_a",selectize=FALSE),actionButton("inspect","Select component"),
 plotengineOutput("process",height="630px"),
 fluidRow(column(6,plotengineOutput("duration",height="430px")),column(6,plotengineOutput("memory",height="430px"))),
 h3("Supplied records for the chosen component (all scenarios and times)"),tableOutput("records"))
server<-function(input,output,session){
 proxies<-list(process=vi_proxy("process",session,chart=f$scene,frames=f$process))
 for(n in names(f$builders))proxies[[n]]<-vi_proxy(n,session,chart=f$builders[[n]],frames=f$frames)
 output$process<-renderVisualizationintelligence(vi_evolution(f$scene,f$process,index=initial,playback_group="live-lineage"))
 for(n in names(f$builders))local({name<-n;builder<-f$builders[[n]];output[[name]]<-renderVisualizationintelligence(vi_evolution(builder,f$frames,index=initial,playback_group="live-lineage",show_controls=FALSE))})
 observeEvent(input$observed,vi_seek(proxies$process,time=8,scenario="observed"))
 observeEvent(input$candidate,vi_seek(proxies$process,time=8,scenario="candidate"))
 observeEvent(input$empty,vi_seek(proxies$process,time=12))
 observeEvent(input$inspect,vi_select(proxies$process,input$component,replace=TRUE))
 output$records<-renderTable({selected<-input$component;f$nodes[f$nodes$id==selected,.(scenario,time,state_kind,id,label,type,group,duration_seconds,memory_mb)]},striped=TRUE)
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 29129L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
