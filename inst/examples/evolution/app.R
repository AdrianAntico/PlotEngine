# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(shiny)
library(PlotEngine)
d<-data.frame(time=c(1L,1L,3L,3L),id=c("A","B","A","C"),value=c(2,4,6,8))
f<-vi_prepare_frames(d,"time","id",frame_registry=data.frame(time=1:3))
chart<-vi_selection(vi_bar(vi_frame_data(f,1),"id","value"),"id")
ui<-fluidPage(titlePanel("Supplied-state review"),actionButton("empty","Show supplied empty state"),actionButton("start","Play"),actionButton("stop","Pause"),plotengineOutput("plot",height="440px"),textOutput("current"))
server<-function(input,output,session){
 output$plot<-renderVisualizationintelligence(vi_evolution(chart,f,labels=c("Initial","Empty supplied state","Recovery")))
 p<-vi_proxy("plot",session,chart,frames=f)
 observeEvent(input$empty,vi_seek(p,frame_key=data.frame(time=2L)))
 observeEvent(input$start,vi_play(p,interval=800))
 observeEvent(input$stop,vi_pause(p))
 output$current<-renderText({s<-vi_state(p);if(is.null(s$playback))"Waiting for visualization" else paste("Supplied state:",s$playback$label)})
}
shinyApp(ui,server)
