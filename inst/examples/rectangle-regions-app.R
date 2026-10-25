library(shiny)
library(VisualizationIntelligence)
source(system.file("examples","rectangle-regions","workflow.R",package="VisualizationIntelligence"))
ui<-fluidPage(h2("Inspect supplied parameter regions"),
 p("Supplied joint rectangles, decision constraints and parameter draws. VI does not infer coverage, probabilities or membership."),
 fluidRow(column(4,selectInput("scenario","Supplied scenario",c("reference","shifted"),selectize=FALSE)),
 column(4,checkboxInput("decision","Show supplied decision region",TRUE)),
 column(4,actionButton("apply","Inspect supplied regions"))),visualizationintelligenceOutput("regions",height="650px"))
server<-function(input,output,session){initial<-make_rectangle_chart();proxy<-vi_proxy("regions",session,initial)
 output$regions<-renderVisualizationintelligence(vi_render(initial))
 observeEvent(input$apply,{vi_update(proxy,chart=make_rectangle_chart(input$scenario,input$decision))})}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 29064L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
