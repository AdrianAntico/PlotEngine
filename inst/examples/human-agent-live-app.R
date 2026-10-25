library(shiny)
library(VisualizationIntelligence)
d<-data.table::data.table(x=c("A","B"),y=c(1,1+.Machine$double.eps))
s<-vi_spec("Bars","d",list(XVar="x",YVar="y"),args=list(title="Live specification"))
ui<-fluidPage(actionButton("update","Apply spec"),visualizationintelligenceOutput("plot"),verbatimTextOutput("receipt"))
server<-function(input,output,session){
 chart<-vi_spec_render(s,list(d=d),render=FALSE)
 output$plot<-renderVisualizationintelligence(vi_render(chart))
 proxy<-vi_proxy("plot",session=session,chart=chart)
 observeEvent(input$update,{
  next_spec<-vi_spec_modify(s,args=list(title="Applied specification"),style=list(mode="dark"))
  updated<-data.table::data.table(x=c("A","B"),y=c(9,1+.Machine$double.eps))
  vi_spec_update(proxy,next_spec,list(d=updated))
 })
 output$receipt<-renderPrint(vi_state(proxy))
}
shinyApp(ui,server)
