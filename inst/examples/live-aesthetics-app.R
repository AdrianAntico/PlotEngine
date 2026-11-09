# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(shiny)
d<-data.table::data.table(id=c("A","B","C"),x=1:3,y=c(1+2^-52,-1/Inf,4),mass=c(1,4,9),region=c("East","West","East"))
chart<-vi_scatter(d,"x","y",title="Supplied observations",zoom=TRUE)
ui<-fluidPage(titlePanel("Customize the live chart through named arguments"),
 actionButton("map","Map supplied color, size and labels"),actionButton("refresh","Replace observations"),
 actionButton("clear","Clear mappings"),actionButton("invalid","Try an unavailable column"),
 actionButton("describe","Use an authored accessible description"),actionButton("auto_description","Restore native description"),
 plotengineOutput("plot",height="500px"),textOutput("error"),verbatimTextOutput("receipt"))
server<-function(input,output,session){
 output$plot<-renderVisualizationintelligence(vi_widget(chart))
 p<-vi_proxy("plot",session,chart);error<-reactiveVal("")
 output$error<-renderText(error());output$receipt<-renderText(jsonlite::toJSON(vi_state(p),auto_unbox=TRUE,null="null",digits=17))
 observeEvent(input$map,{
  vi_update(p,color_by="region",size_by="mass",label_by="id",tooltip_fields=c("id","mass","y"),
   size_range=c(10,36),color_scale=c("#0f6f78","#e9a137"),title="Color, size and labels without nested options")
  vi_events(p,click="function(p){window.namedMappingClicks=(window.namedMappingClicks||0)+1;}")
 })
 observeEvent(input$refresh,vi_update(p,data=d[c(3,1,2)],metadata=list(source=list(id="reordered-supplied-observations")),
  tooltip_formatter="function(p){return p.value.id+': '+(Object.is(p.value.y,-0)?'-0':String(p.value.y));}"))
 observeEvent(input$clear,vi_update(p,color_by=NULL,size_by=NULL,label_by=NULL,tooltip_fields=NULL,tooltip_formatter=NULL,title="Mappings cleared"))
 observeEvent(input$describe,vi_update(p,description="Three supplied observations A, B and C. Values and display mappings are supplied by the analyst."))
 observeEvent(input$auto_description,vi_update(p,description=NULL))
 observeEvent(input$invalid,tryCatch(vi_update(p,size_by="unavailable"),error=function(e)error(conditionMessage(e))))
}
shinyApp(ui,server)
