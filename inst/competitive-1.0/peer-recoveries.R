args<-commandArgs(TRUE);out<-args[1]
.libPaths(c(file.path(dirname(out),"R_LIB_CURRENT"),file.path(dirname(out),"R_LIB"),"C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/Weekly-Product-Release-4/runtime-candidate/library",.libPaths()))
library(data.table);d<-data.table(x=1:3,a=c(2,4,6));precise<-data.table(x=1:3,a=c(1.0000000000000002,.30000000000000004,-.9999999999999999));g<-data.table(x=rep(1:3,2),a=c(2,4,6,3,5,7),region=rep(c("North","South"),each=3))
recipes<-list(
"AutoPlots-area"=quote({w<-AutoPlots::Area(d,PreAgg=FALSE,XVar="x",YVar="a",Smooth=TRUE,ShowSymbol=FALSE,areaStyle.opacity=.35);option<-w$x$opts;option$series[[1L]]$areaStyle<-list(opacity=.35);echarts4r::e_list(w,option)}),
"echarts4r-interactions"=quote(echarts4r::e_on(echarts4r::e_datazoom(echarts4r::e_line(echarts4r::e_charts(d,x),a,showSymbol=TRUE),type="inside",start=0,end=100),query="series",handler=htmlwidgets::JS("function(p){window.__vi_benchmark_click=(window.__vi_benchmark_click||0)+1;}"))),
"echarts4r-area"=quote(echarts4r::e_line(echarts4r::e_charts(d,x),a,smooth=TRUE,showSymbol=FALSE,areaStyle=list(opacity=.35))),
"echarty-uncertainty"=quote({band<-as.data.frame(d);band$lower<-c(1,2,3);band$upper<-c(3,6,9);band$x<-as.character(band$x);echarty::ec.init(band,xAxis=list(type="category"),series=c(list(list(type="line",encode=list(x="x",y="a"))),echarty::ecr.band(band,lower="lower",upper="upper",type="stack")))}),
"AutoPlots-faceted"=quote(AutoPlots::Line(g,PreAgg=FALSE,XVar="x",YVar="a",GroupVar="region",FacetRows=1,FacetCols=2,FacetLevels=c("North","South"),Smooth=FALSE)),
"AutoPlots-precision_configured"=quote({w<-AutoPlots::Line(precise,PreAgg=FALSE,XVar="x",YVar="a",Smooth=FALSE);attr(w$x,"TOJSON_ARGS")<-list(digits=17);w}),
"echarts4r-precision_configured"=quote({w<-echarts4r::e_line(echarts4r::e_charts(precise,x),a);attr(w$x,"TOJSON_ARGS")<-list(digits=17);w}),
"echarty-precision_configured"=quote({w<-echarty::ec.init(precise,series.param=list(type="line"));attr(w$x,"TOJSON_ARGS")<-list(digits=17);w})
)
dir.create(file.path(out,"gallery"));dir.create(file.path(out,"recipes"));results<-list()
for(n in names(recipes)){
 writeLines(deparse(recipes[[n]],width.cutoff=100),file.path(out,"recipes",paste0(n,".R")))
 tryCatch({w<-eval(recipes[[n]]);saveRDS(w,file.path(out,"gallery",paste0(n,".rds")));re<-readRDS(file.path(out,"gallery",paste0(n,".rds")));htmlwidgets::saveWidget(re,file.path(out,"gallery",paste0(n,".html")),selfcontained=FALSE);results[[n]]<-list(constructed=TRUE,readback=identical(serialize(w,NULL),serialize(re,NULL)),scope="supported option/serializer recovery; default failure retained")},error=function(e)results[[n]]<<-list(constructed=FALSE,error=conditionMessage(e)))
}
jsonlite::write_json(results,file.path(out,"RECOVERIES.json"),pretty=TRUE,auto_unbox=TRUE)
