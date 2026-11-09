# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(shiny)
library(PlotEngine)
source(system.file("examples","event-time-views","workflow.R",package="PlotEngine"))
ui<-fluidPage(h2("Inspect supplied competing-event results"),
 p("Right-continuous supplied functions, pointwise interval endpoints and supplied risk counts. No estimator or event allocation is computed by VI."),
 fluidRow(column(4,selectInput("cohort","Supplied cohort",c("standard","alternative"),selectize=FALSE)),
 column(4,selectInput("function_name","Supplied function",c("survival","event_A","event_B"),selectize=FALSE)),
 column(4,actionButton("apply","Inspect supplied results"))),
 plotengineOutput("curve",height="430px"),plotengineOutput("risk",height="330px"))
server<-function(input,output,session){
 initial<-make_event_views();proxies<-lapply(names(initial),function(n)vi_proxy(n,session,initial[[n]]));names(proxies)<-names(initial)
 for(n in names(initial))local({name<-n;chart<-initial[[n]];output[[name]]<-renderVisualizationintelligence(vi_widget(chart))})
 observeEvent(input$apply,{vi_update_many(proxies,charts=make_event_views(input$cohort,input$function_name))})
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 29063L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
