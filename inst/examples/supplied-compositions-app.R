# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(shiny)
library(PlotEngine)
source(system.file("examples","supplied-compositions","workflow.R",package="PlotEngine"))
ui<-fluidPage(h2("Explore supplied three-component compositions"),p("Fractional coordinates are supplied upstream. Original component values are retained; VI does not normalize or fit mixtures. Choose an exact supplied identity to inspect its components."),
 selectInput("scenario","Supplied scenario",c("Reference","Alternative"),selectize=FALSE),
 selectInput("identity","Supplied identity",c(11,12,13,21,22,23,24),selected=21,selectize=FALSE),
 actionButton("apply","Show supplied composition"),fluidRow(column(8,plotengineOutput("ternary",height="560px")),column(4,plotengineOutput("components",height="560px"))))
server<-function(input,output,session){a<-composition_chart();b<-composition_values()
 output$ternary<-renderVisualizationintelligence(vi_render(a));output$components<-renderVisualizationintelligence(vi_widget(b))
 proxies<-list(vi_proxy("ternary",session,a),vi_proxy("components",session,b))
 observeEvent(input$apply,vi_update_many(proxies,charts=list(composition_chart(input$scenario),composition_values(input$scenario,as.integer(input$identity)))))
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 29135L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
