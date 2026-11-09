# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript supplied-density-app.R [PORT]
library(shiny)
library(PlotEngine)
source(system.file("examples","supplied-density","workflow.R",package="PlotEngine"))
ui<-fluidPage(h2("Compare supplied density profiles"),
 p("Prior and model-result ordinates are supplied upstream. All panels share the same coordinate scales. VI does not estimate, normalize, rank models or compute a posterior. Lines connect supplied ordinates visually."),
 selectInput("scenario","Supplied scenario",c("Reference"="reference","Alternative"="alternative"),selectize=FALSE),actionButton("apply","Compare supplied profiles"),
 plotengineOutput("prior",height="310px"),plotengineOutput("model_a",height="310px"),plotengineOutput("model_b",height="310px"))
server<-function(input,output,session){
 board<-density_board("reference");panel_ids<-board$facets$ids
 outputs<-c("prior","model_a","model_b")
 align_panels<-function(b){
  at<-match(panel_ids,b$facets$ids)
  if(anyNA(at))stop("The supplied update does not contain the retained profile panels",call.=FALSE)
  stats::setNames(unname(b$facets$charts[at]),outputs)
 }
 initial<-align_panels(board);proxies<-lapply(names(initial),function(id)vi_proxy(id,session,initial[[id]]));names(proxies)<-names(initial)
 for(id in names(initial))local({name<-id;chart<-initial[[id]];output[[name]]<-renderVisualizationintelligence(vi_render(chart))})
 observeEvent(input$apply,vi_update_many(proxies,charts=align_panels(density_board(input$scenario))))
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 29109L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
