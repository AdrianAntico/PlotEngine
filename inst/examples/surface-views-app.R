# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript surface-views-app.R [PORT]
library(shiny)
library(PlotEngine)
library(data.table)
cells<-fread(system.file("examples","surface-views","cells.csv",package="PlotEngine"))
xs<-c(.1,.2,.3,.4,.5);ys<-c(-2,-1,0,1,2)
make_views<-function(result="density",at_x=.3,at_y=0) {
 selected_result<-result;d<-cells[cells$result==selected_result]
 density<-identical(result,"density")
 vi_surface_views(d,"rate","shift","value",x_values=xs,y_values=ys,at_x=at_x,at_y=at_y,
   x_label="Supplied rate",y_label="Supplied shift",value_label=if(density)"Supplied joint density" else "Supplied intervention elasticity",
   domain=if(density)c(0,.6) else c(-1,1),palette=if(density)c("#f1f5f9","#60a5fa","#172554") else c("#2563eb","#f8fafc","#dc2626"),
   metadata=list(source=list(id="illustrative upstream field results"),result=result,
     units=list(rate="1/day",shift="units",value=if(density)"supplied density units" else "dimensionless elasticity"),
     note="Supplied illustrative results; VI performs no fitting, normalization, differentiation or interpolation"))
}
ui<-fluidPage(h2("Inspect supplied analytical fields"),
 p("Joint density and intervention elasticity supplied upstream. Cross-sections are selected cells, not marginals, conditional distributions or derivatives. Blank cells remain absent or supplied missing; they never become zero."),
 fluidRow(column(3,selectInput("result","Supplied result",c("Joint density"="density","Intervention elasticity"="elasticity"),selectize=FALSE)),
 column(3,selectInput("x","Rate cross-section",xs,selected=.3,selectize=FALSE)),
 column(3,selectInput("y","Shift cross-section",ys,selected=0,selectize=FALSE)),
 column(3,actionButton("apply","Inspect supplied cross-sections"))),
 plotengineOutput("surface",height="430px"),
 fluidRow(column(6,plotengineOutput("x_section",height="330px")),column(6,plotengineOutput("y_section",height="330px"))))
server<-function(input,output,session) {
 initial<-make_views();proxies<-lapply(names(initial),function(n)vi_proxy(n,session,initial[[n]]));names(proxies)<-names(initial)
 for(n in names(initial))local({name<-n;chart<-initial[[n]];output[[name]]<-renderVisualizationintelligence(vi_render(chart))})
 observeEvent(input$apply,{vi_update_many(proxies,charts=make_views(input$result,as.numeric(input$x),as.numeric(input$y)))})
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 28881L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
