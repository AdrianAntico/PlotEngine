# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript supplied-diagnostics-app.R [PORT]
library(shiny)
library(PlotEngine)
source(system.file("examples","supplied-diagnostics","workflow.R",package="PlotEngine"))
ui<-fluidPage(h2("Explore supplied model diagnostics"),p("Select a supplied observation to inspect its marks across four differently ordered diagnostic views. Switching models retains identity. Model B has no supplied influence result for obs-03; absence is not zero influence. All coordinates come from upstream results; VI fits no model or diagnostic."),
 selectInput("model","Supplied model",c("Model A"="A","Model B"="B"),selectize=FALSE),actionButton("apply","Show supplied diagnostics"),
 fluidRow(column(6,plotengineOutput("residuals",height="420px")),column(6,plotengineOutput("qq",height="420px"))),
 fluidRow(column(6,plotengineOutput("scale",height="420px")),column(6,plotengineOutput("influence",height="420px"))))
server<-function(input,output,session){
 initial<-diagnostic_views();proxies<-lapply(names(initial),function(id)vi_proxy(id,session,initial[[id]]));names(proxies)<-names(initial)
 for(id in names(initial))local({name<-id;chart<-initial[[id]];output[[name]]<-renderVisualizationintelligence(vi_widget(chart))})
 observeEvent(input$apply,vi_update_many(proxies,charts=diagnostic_views(input$model)))
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 29123L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
