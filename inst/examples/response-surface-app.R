# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript response-surface-app.R [PORT]
library(shiny)
library(PlotEngine)
source(system.file("examples","response-surface","workflow.R",package="PlotEngine"))
ui<-fluidPage(h2("Explore supplied response surfaces"),
 p("The supplied scenarios contain illustrative elasticity results. VI estimates no derivatives, outcomes or probabilities. Mesh faces and connecting lines are visual interpolation only. Cross-sections select exact grid nodes, not marginals. The 3D view requires WebGL."),
 fluidRow(column(3,selectInput("scenario","Supplied scenario",c("Baseline"="baseline","Intervention"="intervention"),selectize=FALSE)),
 column(3,selectInput("exposure","Exact exposure",0:3,selected=1,selectize=FALSE)),column(3,selectInput("duration","Exact duration",c(0,2,4,6),selected=2,selectize=FALSE)),
 column(3,actionButton("apply","Inspect supplied result"))),
 fluidRow(column(6,plotengineOutput("spatial",height="470px")),column(6,plotengineOutput("surface",height="470px"))),
 fluidRow(column(6,plotengineOutput("x_section",height="320px")),column(6,plotengineOutput("y_section",height="320px"))))
server<-function(input,output,session){
 initial<-response_views();proxies<-lapply(names(initial),function(id)vi_proxy(id,session,initial[[id]]));names(proxies)<-names(initial)
 for(id in names(initial))local({name<-id;chart<-initial[[id]];output[[name]]<-renderVisualizationintelligence(vi_render(chart))})
 observeEvent(input$apply,vi_update_many(proxies,charts=response_views(input$scenario,as.numeric(input$exposure),as.numeric(input$duration))))
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1])else 29115L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
