# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(shiny)
library(PlotEngine)
source(system.file("examples","joint-posterior","workflow.R",package="PlotEngine"))
ui<-fluidPage(h2("Compare supplied joint posterior results"),p("Boundaries, original draws and marginal ordinates are supplied independently. Outlines do not infer fill, holes, containment or verified probability mass. VI does not estimate a posterior or density from these draws."),
 selectInput("scenario","Supplied scenario",c("Reference","Alternative"),selectize=FALSE),actionButton("apply","Show supplied posterior"),
 fluidRow(column(8,plotengineOutput("joint",height="650px")),column(4,plotengineOutput("alpha",height="325px"),plotengineOutput("beta",height="325px"))))
server<-function(input,output,session){v<-posterior_views();output$joint<-renderVisualizationintelligence(vi_render(v$joint));output$alpha<-renderVisualizationintelligence(vi_widget(v$alpha));output$beta<-renderVisualizationintelligence(vi_widget(v$beta))
 proxies<-lapply(names(v),function(n)vi_proxy(n,session,v[[n]]))
 observeEvent(input$apply,vi_update_many(proxies,charts=unname(posterior_views(input$scenario))))
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 29141L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
