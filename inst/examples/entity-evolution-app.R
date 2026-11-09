# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine);library(shiny)
source(system.file("examples/entity-evolution.R",package="PlotEngine"),local=TRUE)
points<-vi_customize(points,tooltip_formatter="function(p){return p.value.entity+' / '+p.value.observation+': '+String(p.value.value);}")
ui<-fluidPage(titlePanel("Follow supplied entities"),actionButton("empty","Empty supplied state"),
 actionButton("select","Select registered Model"),actionButton("return","Returning supplied state"),
 actionButton("callback","Install selection callback"),actionButton("first","Initial supplied state"),
 plotengineOutput("process",height="360px"),
 fluidRow(column(6,plotengineOutput("grouped",height="400px")),column(6,plotengineOutput("points",height="400px"))),
 verbatimTextOutput("receipt"))
server<-function(input,output,session){
 output$process<-renderVisualizationintelligence(vi_evolution(scene,pf,playback_group="observed-live"))
 output$grouped<-renderVisualizationintelligence(vi_evolution(bars,f,playback_group="observed-live",show_controls=FALSE))
 output$points<-renderVisualizationintelligence(vi_evolution(points,f,playback_group="observed-live",show_controls=FALSE))
 p<-vi_proxy("process",session,scene,frames=pf);q<-vi_proxy("points",session,points,frames=f)
 output$receipt<-renderText(jsonlite::toJSON(vi_state(q),auto_unbox=TRUE,null="null",digits=17))
 observeEvent(input$empty,vi_seek(p,time=6))
 observeEvent(input$select,vi_select(q,"Model",replace=TRUE))
 observeEvent(input$return,vi_seek(p,time=9))
 observeEvent(input$first,vi_seek(p,time=0))
 observeEvent(input$callback,vi_events(q,selection="function(p){window.entityCallbacks=(window.entityCallbacks||0)+1;window.lastEntitySelection=p.selection;}"))
}
shinyApp(ui,server)
