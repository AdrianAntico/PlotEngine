# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(shiny)
library(PlotEngine)
source(system.file("examples","supplied-forest","workflow.R",package="PlotEngine"))
ui<-fluidPage(h2("Compare supplied parameter effects"),p("Rows preserve upstream order. Duplicate display labels remain distinct. Missing interval endpoints do not become zero uncertainty. The zero reference is explicitly chosen for this example; VI performs no estimation or significance classification."),
 selectInput("scenario","Supplied scenario",c("Reference","Alternative"),selectize=FALSE),actionButton("apply","Show supplied effects"),plotengineOutput("forest",height="550px"))
server<-function(input,output,session){initial<-forest_chart();output$forest<-renderVisualizationintelligence(vi_render(initial));proxy<-vi_proxy("forest",session,initial)
 observeEvent(input$apply,vi_update(proxy,chart=forest_chart(input$scenario)))
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 29105L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
