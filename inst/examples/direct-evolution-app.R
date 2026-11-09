# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(shiny)
d<-data.table::data.table(t=as.Date(rep(c("2026-01-01","2026-01-05"),each=3,times=2)),
 model=rep(c("Baseline","Candidate"),each=6),id=rep(c("A","B","C"),4),x=rep(1:3,4),
 value=c(1+2^-52,-1/Inf,4,3,7,2,4,2,6,8,3,5))
registry<-data.table::CJ(model=c("Baseline","Candidate"),t=as.Date(c("2026-01-01","2026-01-02","2026-01-05")))
build<-function(frame)vi_selection(vi_scatter(frame,"x","value",label_by="id",y_min=0,y_max=10,title="Direct supplied-table evolution"),"id")
ui<-fluidPage(titlePanel("Supply a table and its roles directly"),actionButton("candidate","Candidate at exact supplied date"),
 actionButton("title","Customize the current live frame"),actionButton("rebind","Rebind the raw supplied table"),
 plotengineOutput("plot",height="500px"),verbatimTextOutput("receipt"))
server<-function(input,output,session){
 output$plot<-renderVisualizationintelligence(vi_evolution(build,d,time="t",keys="id",scenario="model",frame_registry=registry,metadata=list(source=list(id="direct-table"))))
 p<-vi_proxy("plot",session,build,frames=d,time="t",keys="id",scenario="model",frame_registry=registry,metadata=list(source=list(id="direct-table")))
 output$receipt<-renderText(jsonlite::toJSON(vi_state(p),auto_unbox=TRUE,null="null",digits=17))
 observeEvent(input$candidate,vi_seek(p,time=as.Date("2026-01-05"),scenario="Candidate"))
 observeEvent(input$title,vi_update(p,title="Current supplied state customized"))
 observeEvent(input$rebind,vi_bind_frames(p,d,chart=build,time="t",keys="id",scenario="model",frame_registry=registry,metadata=list(source=list(id="raw-table-rebound"))))
}
shinyApp(ui,server)
