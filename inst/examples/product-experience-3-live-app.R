# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# shiny::runApp(system.file("examples","product-experience-3-live-app.R",package="PlotEngine"))
library(shiny)
library(PlotEngine)
library(data.table)
d<-CJ(scenario=c("Base","Stress"),time=c(0,3,9),id=c("A","B","C"))
d[,value:=c(1,1+.Machine$double.eps,3,4,5,6,7,8,9,2,3,4,5,6,7,8,9,10)]
d[,`:=`(x=rep(c(0,100,200),6),y=20,label=id)]
f<-vi_prepare_frames(d,"time","id",scenario="scenario")
links<-d[,.(id=c("ab","bc","ca"),from=c("A","B","C"),to=c("B","C","A")),by=.(scenario,time)]
process<-vi_process_structure(vi_prepare_relationship_frames(f,vi_prepare_frames(links,"time","id",scenario="scenario"),"from","to"),node_label="label")
ui<-fluidPage(actionButton("restyle","Restyle all frames"),actionButton("nextstate","Seek Stress at 9"),actionButton("reject","Try invalid style"),actionButton("shared","Apply shared spec"),verbatimTextOutput("status"),fluidRow(column(6,plotengineOutput("bars",height="500px")),column(6,plotengineOutput("scene",height="500px"))))
server<-function(input,output,session) {
 vi_config(trust = TRUE)
 b<-vi_selection(Bars(vi_frame_data(f,1),"id","value",TitleParams=TitleParams(text="Supplied scenarios")),"id")
 s<-Scene(process,TitleParams=TitleParams(text="Supplied process"),node_width=55,node_height=10)
 output$bars<-renderVisualizationintelligence(vi_render(b));output$scene<-renderVisualizationintelligence(vi_render(s))
 pb<-vi_proxy("bars",session,b);ps<-vi_proxy("scene",session,s)
 session$onFlushed(function(){vi_bind_frames(pb,f,interval=300,playback_group="product3");vi_bind_frames(ps,process,interval=300,playback_group="product3")},once=TRUE)
 status<-reactiveVal("Ready")
 observeEvent(input$restyle,{
  vi_design_apply(pb,vi_design(mode="dark",colors="#38bdf8"))
  vi_customize(pb,title="Restyled supplied scenarios",font_family="Georgia",y_formatter="{value} units",label_overlap=TRUE,on_click=htmlwidgets::JS("function(p){window.viProductClicks=(window.viProductClicks||0)+1;window.viProductLastValue=p.value.value;}"))
  vi_design_apply(ps,vi_design(mode="dark",colors="#38bdf8",fill="gradient"))
  vi_customize(ps,font_family="Georgia",labels=FALSE)
  status("Style submitted; inspect browser receipts")
 })
 observeEvent(input$nextstate,{vi_seek(pb,time=9,scenario="Stress");status("Exact supplied Stress at 9 requested")})
 observeEvent(input$reject,{status(tryCatch({vi_customize(pb,label_width=-1);"Unexpected"},error=function(e)paste("Refused:",conditionMessage(e))))})
 observeEvent(input$shared,{
  spec<-vi_spec("Bars","supplied",mapping=list(XVar="id",YVar="value"),args=list(title="Spec supplied states",font_family="Georgia",y_formatter="{value} units"),style=list(mode="dark",colors="#e07a2f"),frames=list(data_ref="supplied",time="time",keys="id",scenario="scenario",interval=300))
  vi_spec_update(pb,spec,list(supplied=d));status("Shared specification submitted")
 })
 output$status<-renderText({text<-status();if(startsWith(text,"Style submitted")&&vi_ready(pb)&&vi_ready(ps))"Styles applied" else if(text=="Shared specification submitted"&&vi_ready(pb))"Shared specification applied" else text})
}
shinyApp(ui,server)
