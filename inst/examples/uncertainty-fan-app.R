# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript uncertainty-fan-app.R [PORT]
library(shiny)
library(PlotEngine)
library(data.table)
fixtures<-system.file("examples","uncertainty-fan",package="PlotEngine")
summary<-fread(file.path(fixtures,"summary.csv"));paths<-fread(file.path(fixtures,"paths.csv"))
make_views<-function(scenario="baseline",show="both") {
 selected_scenario<-scenario
 d<-summary[summary$scenario==selected_scenario];p<-paths[paths$scenario==selected_scenario]
 interval<-function(id,lo,hi,level)list(id=id,target=vi_ref("estimate"),lower=vi_ref(lo),upper=vi_ref(hi),kind="prediction",level=level)
 meta<-list(source=list(id="illustrative supplied scenario results"),scenario=scenario,state_kind="supplied_simulated",
  limitations="Illustrative supplied results; no estimation, calibration or future-state inference by VI",
  units=lapply(c("estimate","lower90","upper90","lower50","upper50"),function(n)list(ref=vi_ref(n),unit="units")),
  uncertainty=list(interval("outer","lower90","upper90",.9),interval("central","lower50","upper50",.5)))
 ids<-if(show=="both")c("outer","central") else "central"
 fan<-vi_interval_fan(d,"time","estimate",ids,title="Supplied predictive intervals",palette=c("#64748b","#2563eb"),metadata=meta,
  native=list(xAxis=list(name="Supplied time (days)",min=0,max=9),yAxis=list(min=0,max=45)))
 trajectories<-vi_line(p,"time","value",group="draw",title="Supplied simulation trajectories",x_label="Supplied time (days)",y_label="Supplied value (units)",
  x_min=0,x_max=9,y_min=0,y_max=45,metadata=list(source=list(id="illustrative upstream simulated paths"),scenario=scenario,state_kind="supplied_simulated",
  limitations="Three supplied paths; not a Monte Carlo estimate or the source of displayed interval endpoints"))
 list(fan=fan,trajectories=trajectories)
}
ui<-fluidPage(h2("Inspect supplied uncertainty and simulation paths"),
 p("Intervals and trajectories are separate supplied results. Bands join adjacent supplied coordinates visually; they do not estimate quantiles or generate future observations."),
 fluidRow(column(4,selectInput("scenario","Supplied scenario",c("baseline","intervention"),selectize=FALSE)),
 column(4,selectInput("intervals","Displayed intervals",c("90% and 50%"="both","50% only"="central"),selectize=FALSE)),
 column(4,actionButton("apply","Inspect supplied results"))),
 plotengineOutput("fan",height="430px"),plotengineOutput("trajectories",height="360px"))
server<-function(input,output,session){
 initial<-make_views();proxies<-lapply(names(initial),function(n)vi_proxy(n,session,initial[[n]]));names(proxies)<-names(initial)
 for(n in names(initial))local({name<-n;chart<-initial[[n]];output[[name]]<-renderVisualizationintelligence(vi_widget(chart))})
 observeEvent(input$apply,{vi_update_many(proxies,charts=make_views(input$scenario,input$intervals))})
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 29062L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
