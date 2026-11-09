# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript phase-explorer-app.R [PORT]
library(shiny)
library(PlotEngine)
source(system.file("examples","phase-explorer","workflow.R",package="PlotEngine"))
fixture<-phase_fixture()
ui<-fluidPage(h2("Explore supplied phase-space states"),
 p("Observed and supplied simulated paths have irregular observation times. Only exact supplied current states are marked; missing entities remain absent. Lines connect supplied coordinates visually, without creating analytical states."),
 actionButton("observed","Observed state at 0.5"),actionButton("simulated","Simulated state at 1.8"),
 actionButton("empty","Registered empty state at 6"),
 plotengineOutput("phase",height="440px"),
 fluidRow(column(6,plotengineOutput("x",height="400px")),
          column(6,plotengineOutput("y",height="400px"))),
 verbatimTextOutput("receipt"))
server<-function(input,output,session){
 proxies<-lapply(names(fixture$builders),function(name)vi_proxy(name,session,chart=fixture$builders[[name]],frames=fixture$frames))
 names(proxies)<-names(fixture$builders)
 for(name in names(fixture$builders))local({n<-name;b<-fixture$builders[[n]]
  output[[n]]<-renderVisualizationintelligence(vi_evolution(b,fixture$frames,playback_group="live-phase",interval=900))
 })
 observeEvent(input$observed,vi_seek(proxies$phase,time=.5))
 observeEvent(input$simulated,vi_seek(proxies$phase,time=1.8))
 observeEvent(input$empty,vi_seek(proxies$phase,time=6))
 output$receipt<-renderText(jsonlite::toJSON(vi_state(proxies$phase),auto_unbox=TRUE,null="null",digits=17))
}
args<-commandArgs(trailingOnly=TRUE);port<-if(length(args))as.integer(args[1]) else 29103L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
