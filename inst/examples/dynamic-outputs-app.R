# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(shiny)
base<-vi_bar(data.frame(category=c("A","B"),value=c(2,4)),"category","value",title="Initial supplied values",labels=FALSE)
next_chart<-vi_bar(data.frame(category=c("A","B"),value=c(1+2^-52,-1/Inf)),"category","value",title="Exact supplied replacement",labels=FALSE,
 metadata=list(source=list(id="replacement")))
ui<-fluidPage(titlePanel("Updates across dynamically mounted outputs"),
 actionButton("batch","Queue a coordinated batch, then mount its peer"),
 actionButton("timeout","Send to an absent output"),actionButton("ready","Update the mounted chart independently"),
 actionButton("recover","Mount the timed-out output and retry"),
 plotengineOutput("ready_plot",height="300px"),uiOutput("late_ui"),uiOutput("recover_ui"),
 verbatimTextOutput("receipt"))
server<-function(input,output,session){
 show_late<-reactiveVal(FALSE);show_recover<-reactiveVal(FALSE)
 output$ready_plot<-renderVisualizationintelligence(vi_widget(base))
 output$late_ui<-renderUI(if(show_late())plotengineOutput("late_plot",height="300px"))
 output$recover_ui<-renderUI(if(show_recover())plotengineOutput("recover_plot",height="300px"))
 output$late_plot<-renderVisualizationintelligence(vi_widget(base))
 output$recover_plot<-renderVisualizationintelligence(vi_widget(base))
 p<-vi_proxy("ready_plot",session,base);q<-vi_proxy("late_plot",session,base);r<-vi_proxy("recover_plot",session,base)
 output$receipt<-renderText(jsonlite::toJSON(list(ready=vi_state(p),late=vi_state(q),recover=vi_state(r)),auto_unbox=TRUE,null="null",digits=17))
 observeEvent(input$batch,{
  vi_update_many(list(p,q),charts=list(next_chart,next_chart))
  # later is already a Shiny runtime dependency; no VI dependency is added.
  later::later(function(){if(!session$isClosed())show_late(TRUE)},delay=.5)
 })
 observeEvent(input$timeout,vi_update(r,chart=next_chart))
 observeEvent(input$ready,vi_update(p,title="Mounted chart remains responsive"))
 observeEvent(input$recover,{show_recover(TRUE);vi_update(r,chart=next_chart)})
}
shinyApp(ui,server)
