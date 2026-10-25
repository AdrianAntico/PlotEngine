library(shiny)
library(VisualizationIntelligence)
source(system.file("examples","operating-points","workflow.R",package="VisualizationIntelligence"))
fixture<-operating_fixture()
ui<-fluidPage(h2("Explore supplied model operating points"),p("Rates, precision, recall, thresholds and confusion counts are supplied upstream. VI selects exact registered results, without computing metrics, choosing a threshold or ranking models. Dashed lines are visual guides only."),
 actionButton("model_a","Model A at 0.45"),actionButton("model_b","Model B at 0.50"),
 fluidRow(column(4,visualizationintelligenceOutput("roc",height="500px")),column(4,visualizationintelligenceOutput("precision_recall",height="500px")),column(4,visualizationintelligenceOutput("counts",height="500px"))))
server<-function(input,output,session){
 proxies<-lapply(names(fixture$builders),function(n)vi_proxy(n,session,chart=fixture$builders[[n]],frames=fixture$frames));names(proxies)<-names(fixture$builders)
 for(n in names(fixture$builders))local({name<-n;b<-fixture$builders[[n]];output[[name]]<-renderVisualizationintelligence(vi_evolution(b,fixture$frames,playback_group="live-operating"))})
 observeEvent(input$model_a,vi_seek(proxies$roc,frame_key=data.table(model="Model A",threshold=.45)))
 observeEvent(input$model_b,vi_seek(proxies$roc,frame_key=data.table(model="Model B",threshold=.50)))
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 29111L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
