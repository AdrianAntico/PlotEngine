# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(shiny)
library(PlotEngine)
source(system.file("examples","hierarchy-intervals","workflow.R",package="PlotEngine"))
ui<-fluidPage(h2("Inspect supplied hierarchical contributions and uncertainty"),p("Two distinct upstream exports: declared additive point values and supplied interval results. Area encodes point values only. The interval companion remains visible; a point without a segment means its interval was not supplied. VI does not estimate, pool, normalize or infer coverage."),
 selectInput("scenario","Supplied scenario",c("Reference","Alternative"),selectize=FALSE),selectInput("branch","Interval branch",c("Operations","Research"),selectize=FALSE),actionButton("apply","Show supplied results"),
 plotengineOutput("hierarchy",height="500px"),plotengineOutput("intervals",height="380px"))
server<-function(input,output,session){v<-hierarchy_interval_views();output$hierarchy<-renderVisualizationintelligence(vi_widget(v$hierarchy));output$intervals<-renderVisualizationintelligence(vi_render(v$intervals));p<-list(vi_proxy("hierarchy",session,v$hierarchy),vi_proxy("intervals",session,v$intervals));observeEvent(input$apply,vi_update_many(p,charts=unname(hierarchy_interval_views(input$scenario,input$branch))))}
a<-commandArgs(trailingOnly=TRUE);runApp(shinyApp(ui,server),host="127.0.0.1",port=if(length(a))as.integer(a[1]) else 29155L,launch.browser=FALSE)
