# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Run with shiny::runApp(system.file("examples","product-maturity-6-live-app.R",package="PlotEngine"))
library(shiny)
library(PlotEngine)
mk<-function(n)Bars(data.frame(x=1:3,y=n+0:2),"x","y",TitleParams=TitleParams(text=paste("Supplied",n)),on_click=htmlwidgets::JS("function(){window.viCallbacks=(window.viCallbacks||0)+1;}"))
ui<-fluidPage(h2("Live lifecycle stress"),tags$script(HTML("window.viReceipts=[];$(document).on('shiny:inputchanged',function(e){if(/_vi_state$/.test(e.name)){try{var r=typeof e.value==='string'?JSON.parse(e.value):e.value;window.viReceipts.push({id:e.name,receipt:r});if(window.viReceipts.length>2000)window.viReceipts.shift();}catch(ignore){}}});")),actionButton("batch","Queue overlapping batch"),actionButton("anchor_edit","Update shared chart"),actionButton("independent","Update independent chart"),actionButton("late_edit","Update delayed chart"),actionButton("stress","Rapid successive updates"),verbatimTextOutput("readiness"),actionButton("mount","Mount delayed chart"),actionButton("remove","Remove delayed chart"),tags$div(id="late-slot"),verbatimTextOutput("action"),plotengineOutput("anchor",height="330px"),plotengineOutput("other",height="330px"))
server<-function(input,output,session){
 vi_config(trust = TRUE)
 mounted<-FALSE;c<-mk(1);output$late<-renderVisualizationintelligence(vi_render(c));output$anchor<-renderVisualizationintelligence(vi_render(c));output$other<-renderVisualizationintelligence(vi_render(c))
 pa<-vi_proxy("anchor",session,c);po<-vi_proxy("other",session,c);pl<-vi_proxy("late",session,c);action<-reactiveVal("Ready")
 observeEvent(input$batch,{vi_update_many(list(pl,pa),charts=list(mk(10),mk(20)));action("Batch sent")})
 observeEvent(input$anchor_edit,{vi_update(pa,chart=mk(30));action("Shared edit sent")})
 observeEvent(input$independent,{vi_update(po,chart=mk(40));action("Independent edit sent")})
 observeEvent(input$late_edit,{vi_update(pl,chart=mk(50));action("Late edit sent")})
 observeEvent(input$mount,{if(!mounted){insertUI("#late-slot",ui=tags$div(id="late-wrap",plotengineOutput("late",height="330px")));mounted<<-TRUE}})
 observeEvent(input$remove,{if(mounted){removeUI("#late-wrap");mounted<<-FALSE}})
 observeEvent(input$stress,{for(i in 1:40){vi_update(pa,chart=mk(100+i));if(i%%4==0)vi_update(po,chart=mk(200+i))};action("Stress sent")})
 output$readiness<-renderText(jsonlite::toJSON(list(anchor=vi_ready(pa),other=vi_ready(po),late=vi_ready(pl)),auto_unbox=TRUE))
 output$action<-renderText(action())
}
shinyApp(ui,server)
