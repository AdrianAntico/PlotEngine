# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Run with shiny::runApp(system.file("examples/scenario-evolution-app.R", package="PlotEngine"))
library(PlotEngine)
library(shiny)
source(system.file("examples/scenario-evolution.R",package="PlotEngine"),local=TRUE)
ui<-fluidPage(titlePanel("Navigate supplied scenarios"),
 actionButton("stress","Stress at quarter time"),actionButton("last","Last supplied time"),
 actionButton("empty","Baseline empty state"),actionButton("invalid","Unavailable exact time"),
 actionButton("customize","Customize current state"),textOutput("notice"),
 fluidRow(column(6,plotengineOutput("process",height="500px")),
          column(6,plotengineOutput("values",height="500px"))),
 verbatimTextOutput("receipt"))
server<-function(input,output,session){
 output$process<-renderVisualizationintelligence(vi_evolution(scene,process,playback_group="live-scenarios"))
 output$values<-renderVisualizationintelligence(vi_evolution(points,f,playback_group="live-scenarios"))
 p<-vi_proxy("process",session,scene,frames=process);q<-vi_proxy("values",session,points,frames=f)
 notice<-reactiveVal("");output$notice<-renderText(notice())
 output$receipt<-renderText(jsonlite::toJSON(vi_state(p),auto_unbox=TRUE,null="null",digits=17))
 observeEvent(input$stress,vi_seek(p,time=.25,scenario="Stress"))
 observeEvent(input$last,vi_seek(p,time=7.5))
 observeEvent(input$empty,vi_seek(p,time=2,scenario=list(scenario="Baseline")))
 observeEvent(input$invalid,tryCatch(vi_seek(p,time=6),error=function(e)notice(conditionMessage(e))))
 observeEvent(input$customize,vi_update(q,title="Current supplied state",y_max=14,x_max=350))
}
shinyApp(ui,server)
