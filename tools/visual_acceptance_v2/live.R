args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()))
library(shiny);library(VisualizationIntelligence);library(data.table)
d<-data.table(x=1:12,temperature=c(12,14,16,13,15,18,17,20,18,16,15,19),volume=c(1200,1400,1300,1700,1800,2100,1900,1600,2200,2400,1900,2500))
base<-Lines(d,'x','temperature',layers=list(vi_layer('volume','bar',axis='right',name='Volume')),secondary_label='Volume (L)',height=600)
ui<-fluidPage(actionButton('theme','Journal theme'),actionButton('stroke','Custom stroke'),actionButton('reopen','Save and reopen'),visualizationintelligenceOutput('plot',height='600px'))
server<-function(input,output,session){
 output$plot<-renderVisualizationintelligence(vi_render(base));p<-vi_proxy('plot',session,base)
 observeEvent(input$theme,{vi_update(p,chart=vi_customize(p$chart,theme='journal'))})
 observeEvent(input$stroke,{vi_update(p,chart=vi_customize(p$chart,line_width=4))})
 observeEvent(input$reopen,{f<-tempfile(fileext='.rds');vi_save(p$chart,f);vi_update(p,chart=vi_open(f));unlink(f)})
}
runApp(shinyApp(ui,server),host='127.0.0.1',port=8891,launch.browser=FALSE)
