# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# shiny::runApp(system.file("examples","product-completion-4-live-app.R",package="PlotEngine"))
library(shiny)
library(PlotEngine)
library(data.table)
d<-CJ(scenario=c("Base","Stress"),time=c(0,3,11),id=c("North","Central","South"))
d[,value:=seq_len(.N)];d$value[1]<-1+.Machine$double.eps
f<-vi_prepare_frames(d,"time","id",scenario="scenario")
ui<-fluidPage(h2("Supplied states, reusable presentation"),actionButton("style","Restyle without replacing frames"),actionButton("design","Apply reusable dark design"),actionButton("seek","Seek Stress at11"),actionButton("reject","Try invalid label width"),verbatimTextOutput("status"),fluidRow(column(6,plotengineOutput("bars",height="520px")),column(6,plotengineOutput("lines",height="520px"))))
server<-function(input,output,session){
 vi_config(trust = TRUE)
 b<-vi_selection(Bars(vi_frame_data(f,1),"id","value",description="Supplied regional values",controls=vi_controls(group="completion4-linked"),on_click=htmlwidgets::JS("function(p){window.viCompletionClicks=(window.viCompletionClicks||0)+1;}")),"id",scope="entity")
 l<-vi_selection(Lines(vi_frame_data(f,1),"id","value",controls=vi_controls(group="completion4-linked")),"id",scope="entity")
 output$bars<-renderVisualizationintelligence(vi_render(b));output$lines<-renderVisualizationintelligence(vi_render(l))
 pb<-vi_proxy("bars",session,b);pl<-vi_proxy("lines",session,l)
 session$onFlushed(function(){vi_bind_frames(pb,f,interval=800,playback_group="completion4");vi_bind_frames(pl,f,interval=800,playback_group="completion4")},once=TRUE)
 edits<-0L;status<-reactiveVal("Ready")
 observeEvent(input$style,{edits<<-edits+1L;vi_customize(pb,title=paste("Edit",edits),font_family="Georgia",y_formatter="{value} units");vi_customize(pl,title=paste("Coordinated edit",edits),font_family="Georgia",y_formatter="{value} units");status("Styling")})
 observeEvent(input$design,{design<-vi_design(mode="dark",colors="#38bdf8");vi_design_apply(pb,design);vi_design_apply(pl,design);status("Styling")})
 observeEvent(input$seek,{vi_seek(pb,time=11,scenario="Stress");status("Seek requested")})
 observeEvent(input$reject,{status(tryCatch({vi_customize(pb,label_width=-1);"Unexpected"},error=function(e)paste("Refused:",conditionMessage(e))))})
 output$status<-renderText({if(status()=="Styling"&&vi_ready(pb)&&vi_ready(pl))"Style applied" else status()})
}
shinyApp(ui,server)
