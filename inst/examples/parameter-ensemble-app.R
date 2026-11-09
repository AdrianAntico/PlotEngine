# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript parameter-ensemble-app.R [PORT]
library(shiny)
library(PlotEngine)
library(data.table)
fixtures<-system.file("examples","parameter-ensemble",package="PlotEngine")
draws<-fread(file.path(fixtures,"draws.csv"));domains<-fread(file.path(fixtures,"domains.csv"))
variables<-domains$variable;cohorts<-unique(draws$cohort);palette<-c("#2563eb","#d97706")
make_views<-function(cohort="All",x="rate",y="loss") {
 selected_cohort<-cohort
 d<-if(cohort=="All")draws else draws[draws$cohort==selected_cohort]
 colors<-palette[match(unique(d$cohort),cohorts)]
 meta<-list(source=list(id="illustrative supplied parameter ensemble"),cohort_filter=cohort,
   meaning="Owner-supplied parameter candidates; no fitting or posterior inference in VI",domains=as.data.frame(domains))
 axes<-lapply(seq_len(nrow(domains)),function(i)list(dim=i-1L,name=domains$label[i],type="value",min=domains$min[i],max=domains$max[i]))
 ensemble<-vi_parallel(d,variables,id="draw",group="cohort",title="Supplied multivariate parameter ensemble",
   palette=colors,line_width=2,opacity=.65,native=list(parallelAxis=axes),metadata=meta)
 dx<-domains[variable==x];dy<-domains[variable==y]
 pair<-vi_scatter(d,x,y,color_by="cohort",label_by="draw",tooltip_fields=c("draw","cohort",variables),
   color_scale=colors,title="Inspect a supplied parameter pair",x_label=dx$label,y_label=dy$label,
   x_min=dx$min,x_max=dx$max,y_min=dy$min,y_max=dy$max,metadata=meta)
 list(ensemble=ensemble,pair=pair)
}
ui<-fluidPage(h2("Explore supplied parameter ensembles"),
 p("Illustrative upstream candidates. Display domains are supplied and fixed across cohorts; no normalization, correlations or posterior estimates are computed."),
 fluidRow(column(3,selectInput("cohort","Cohort",choices=c("All",cohorts),selectize=FALSE)),
 column(3,selectInput("x","Horizontal parameter",choices=variables,selected="rate",selectize=FALSE)),
 column(3,selectInput("y","Vertical parameter",choices=variables,selected="loss",selectize=FALSE)),
 column(3,actionButton("apply","Inspect supplied parameters"))),
 plotengineOutput("ensemble",height="390px"),plotengineOutput("pair",height="400px"))
server<-function(input,output,session) {
 initial<-make_views();proxies<-lapply(names(initial),function(n)vi_proxy(n,session,initial[[n]]));names(proxies)<-names(initial)
 for(n in names(initial))local({name<-n;chart<-initial[[n]];output[[name]]<-renderVisualizationintelligence(if(inherits(chart,"vi_visualization"))vi_widget(chart) else vi_render(chart))})
 observeEvent(input$apply,{
  if(input$x==input$y){showNotification("Choose two different parameters.",type="message");return()}
  vi_update_many(proxies,charts=make_views(input$cohort,input$x,input$y))
 })
}
a<-commandArgs(trailingOnly=TRUE);port<-if(length(a))as.integer(a[1]) else 28861L
runApp(shinyApp(ui,server),host="127.0.0.1",port=port,launch.browser=FALSE)
