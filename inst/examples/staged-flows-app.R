# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(shiny)
library(PlotEngine)
source(system.file("examples","staged-flows","workflow.R",package="PlotEngine"))
ui<-fluidPage(h2("Explore supplied staged cohort flows"),p("Widths represent supplied nonnegative flow counts. Stage identities remain distinct even when display labels repeat. Population counts are supplied independently; VI does not balance, normalize, infer transition probabilities or predict outcomes."),
 selectInput("scenario","Supplied scenario",c("Reference","Intervention"),selectize=FALSE),selectInput("stage","Inspect supplied stage",c("Intake","Action","Outcome"),selected="Outcome",selectize=FALSE),actionButton("apply","Show supplied flows"),
 plotengineOutput("flow",height="580px"),plotengineOutput("population",height="360px"))
server<-function(input,output,session){v<-staged_flow_views();output$flow<-renderVisualizationintelligence(vi_widget(v$flow));output$population<-renderVisualizationintelligence(vi_widget(v$population));proxies<-list(vi_proxy("flow",session,v$flow),vi_proxy("population",session,v$population))
 observeEvent(input$apply,vi_update_many(proxies,charts=unname(staged_flow_views(input$scenario,input$stage))))
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 29145L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
