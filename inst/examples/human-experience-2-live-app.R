# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# shiny::runApp(system.file("examples","human-experience-2-live-app.R",package="PlotEngine"))
library(shiny)
library(PlotEngine)
library(data.table)
quarters<-data.table(id=c("A","B"),value=c(1,1+.Machine$double.eps))
nodes<-data.table(t=c(0,0,3,3),id=c("A","B","B","C"),x=c(10,110,110,210),y=c(30,30,30,30),label=c("Input","Output","Output","Recovery"))
links<-data.table(t=c(0,3),id=c("ab","bc"),from=c("A","B"),to=c("B","C"))
process<-vi_process_structure(vi_prepare_relationship_frames(vi_prepare_frames(nodes,"t","id"),vi_prepare_frames(links,"t","id"),"from","to"),node_label="label")
forest_data<-data.table(label=c("A","B"),estimate=c(1,2),lower=c(.5,1.5),upper=c(1.5,2.5))
field<-data.table(x=c(0,1,0,1),y=c(0,0,1,1),value=c(0,.25,.5,1))
ui<-fluidPage(actionButton("update","Update all"),actionButton("reject","Try invalid transport"),verbatimTextOutput("status"),fluidRow(column(6,plotengineOutput("bars")),column(6,plotengineOutput("scene"))),fluidRow(column(6,plotengineOutput("forest")),column(6,plotengineOutput("surface"))))
server<-function(input,output,session){
 vi_config(trust = TRUE)
 b<-vi_selection(Bars(quarters,"id","value",orientation="horizontal",TitleParams=TitleParams(text="Supplied values")),"id")
 s<-Scene(process,TitleParams=TitleParams(text="Supplied process"))
 f<-Forest(forest_data,"label","estimate","lower","upper")
 g<-Surface3D(field,"x","y","value")
 output$bars<-renderVisualizationintelligence(vi_render(b));output$scene<-renderVisualizationintelligence(vi_render(s));output$forest<-renderVisualizationintelligence(vi_render(f));output$surface<-renderVisualizationintelligence(vi_render(g))
 pb<-vi_proxy("bars",session,b);ps<-vi_proxy("scene",session,s);pf<-vi_proxy("forest",session,f);pg<-vi_proxy("surface",session,g)
 result<-reactiveVal("Ready")
 observeEvent(input$update,{
  d<-data.table(id=c("A","B"),value=c(9,1+.Machine$double.eps))
  vi_update(pb,data=d,font_family="Georgia",padding=36,on_click=htmlwidgets::JS("function(p){window.viHumanClicked=true;}"))
  vi_update(ps,data=vi_relationship_frame(process,2),theme="midnight",labels=FALSE,font_size=17,font_family="Georgia")
  f2<-data.table(label=c("A","B"),estimate=c(2,3),lower=c(1.5,2.5),upper=c(2.5,3.5))
  vi_update(pf,chart=Forest(f2,"label","estimate","lower","upper"),palette=c("#00aabb","#cc3300"),font_family="Georgia",legend="bottom")
  g2<-data.table(x=c(0,1,0,1),y=c(0,0,1,1),value=c(0,.5,1,2))
  vi_update(pg,chart=Surface3D(g2,"x","y","value"),theme="midnight",font_size=16)
  result("Submitted; inspect browser acknowledgements")
 })
 observeEvent(input$reject,{
  result(tryCatch({bad<-copy(forest_data);bad$estimate[1]<-Inf;vi_update(pf,chart=Forest(bad,"label","estimate","lower","upper"));"Unexpected"},error=function(e)paste("Refused before transport:",conditionMessage(e))))
 })
 output$status<-renderText(result())
}
shinyApp(ui,server)
