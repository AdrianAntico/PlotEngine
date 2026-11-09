# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript transition-system-app.R [PORT]
# Uses an installed VI package and its public Shiny/live interfaces.
library(shiny)
library(PlotEngine)
library(data.table)
fixtures <- system.file("examples","transition-system",package="PlotEngine")
states <- fread(file.path(fixtures,"states.csv"))
transitions <- fread(file.path(fixtures,"transitions.csv"))
holding <- fread(file.path(fixtures,"holding.csv"))
populations <- fread(file.path(fixtures,"populations.csv"))
make_views <- function(state, branch) vi_transition_views(states,
 transitions[scenario==branch],holding[scenario==branch],populations[scenario==branch],
 focus=state,value_label=paste("Supplied interval probability /",branch),
 holding_label="Supplied density",time_label="Elapsed days",value_limits=c(0,1),
 metadata=list(source=list(id="illustrative upstream transition-system export"),
 scenario=branch,state_kind="supplied_simulation",note="No estimates or future states calculated by VI"))
ui<-fluidPage(h2("Explore supplied state transitions"),
 p("Illustrative supplied simulations. Missing transitions are not zeros; no future states are calculated here."),
 fluidRow(column(4,selectInput("state","State",choices=setNames(seq_len(nrow(states)),states$label),selectize=FALSE)),
 column(4,selectInput("scenario","Scenario",choices=c("baseline","intervention"),selectize=FALSE)),
 column(4,actionButton("apply","Apply supplied state/scenario"))),
 fluidRow(column(6,plotengineOutput("matrix",height="380px")),column(6,plotengineOutput("network",height="380px"))),
 fluidRow(column(6,plotengineOutput("holding",height="380px")),column(6,plotengineOutput("population",height="380px"))))
server<-function(input,output,session) {
 initial<-make_views(states$id[1],"baseline")
 proxies<-lapply(names(initial),function(n)vi_proxy(n,session,initial[[n]]));names(proxies)<-names(initial)
 for(n in names(initial))local({name<-n;chart<-initial[[name]]
   output[[name]]<-renderVisualizationintelligence(vi_render(chart))})
 observeEvent(input$apply,{
   views<-make_views(states$id[as.integer(input$state)],input$scenario)
   vi_update_many(proxies,charts=views)
 })
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 28841L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
