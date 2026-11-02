# Run with the installed package. Public Shiny update and persistence example.
library(shiny);library(VisualizationIntelligence);library(data.table)
d<-data.table(x=1:12,y=c(2,4,7,3,8,5,9,4,8,12,7,10));base<-Lines(d,'x','y',height=560)
ui<-fluidPage(actionButton('theme','Editorial theme'),actionButton('stroke','Thicker line'),actionButton('reopen','Save and reopen'),visualizationintelligenceOutput('plot',height='560px'))
server<-function(input,output,session){
 output$plot<-renderVisualizationintelligence(vi_render(base));p<-vi_proxy('plot',session,base)
 observeEvent(input$theme,{vi_update(p,theme=vi_theme('editorial'))})
 observeEvent(input$stroke,{vi_update(p,line_width=5)})
 observeEvent(input$reopen,{f<-tempfile(fileext='.rds');vi_save(p$chart,f);vi_update(p,chart=vi_open(f));unlink(f)})
}
runApp(shinyApp(ui,server),host='127.0.0.1',port=8877,launch.browser=FALSE)
