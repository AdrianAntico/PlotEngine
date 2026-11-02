# Run with the installed package. Public Shiny update and persistence example.
library(shiny);library(VisualizationIntelligence);library(data.table)
d<-as.data.table(jsonlite::fromJSON('tools/visual_acceptance/parallel-data.json'));base<-Parallel(d,names(d)[1:6],height=600)
ui<-fluidPage(actionButton('theme','Editorial theme'),actionButton('stroke','Thicker line'),actionButton('reopen','Save and reopen'),visualizationintelligenceOutput('plot',height='560px'))
server<-function(input,output,session){
 output$plot<-renderVisualizationintelligence(vi_render(base));p<-vi_proxy('plot',session,base)
 observeEvent(input$theme,{vi_update(p,theme=vi_theme('editorial'))})
 observeEvent(input$stroke,{vi_update(p,native=list(series=list(list(lineStyle=list(width=2)))))})
 observeEvent(input$reopen,{f<-tempfile(fileext='.rds');vi_save(p$chart,f);vi_update(p,chart=vi_open(f));unlink(f)})
}
runApp(shinyApp(ui,server),host='127.0.0.1',port=8877,launch.browser=FALSE)
