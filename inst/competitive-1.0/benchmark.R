args<-commandArgs(TRUE);stopifnot(length(args)==2L)
root<-normalizePath(args[1],winslash="/");out<-normalizePath(args[2],winslash="/",mustWork=TRUE)
.libPaths(c(file.path(dirname(out),"R_LIB_CURRENT"),file.path(dirname(out),"R_LIB"),"C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/VisualizationIntelligence-0.3.0-Codex/check-317515b/VisualizationIntelligence.Rcheck","C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/Weekly-Product-Release-4/runtime-candidate/library",.libPaths()))
extra_libraries<-Sys.getenv(c("VI_BACKEND_LIBRARY","VI_COMPETITOR_CURRENT_LIBRARY","VI_COMPETITOR_LIBRARY","VI_DEPENDENCY_LIBRARY"));.libPaths(c(extra_libraries[nzchar(extra_libraries)],.libPaths()))
library(VisualizationIntelligence);library(data.table)
source(file.path(root,"candidates.R"));source(file.path(root,"generated-appearance.R"))
d<-data.table(x=c(1,2,3),a=c(2,4,6),b=c(3,5,7),rate=c(.1,.2,.3),lower=c(1,2,3),upper=c(3,6,9))
d2<-data.table(x=c(1,3,5),a=c(10,20,30))
g<-data.table(x=rep(c(1,2,3),2),a=c(2,4,6,3,5,7),region=rep(c("North","South"),each=3))
partitions<-list(North=g[region=="North",c("x","a"),with=FALSE],South=g[region=="South",c("x","a"),with=FALSE])
meta<-list(source=list(id="competitive-1.0-frozen-illustrative"),units=list(list(ref=vi_ref("a"),unit="count"),list(ref=vi_ref("b"),unit="count"),list(ref=vi_ref("rate"),unit="ratio")))
meta2<-list(source=list(id="competitive-1.0-frozen-illustrative"),units=list(list(ref=vi_ref("a"),unit="count")))
# Remove unrelated references rather than fabricate role coverage for new tables.
umeta<-list(source=list(id="competitive-1.0-supplied-intervals"),units=lapply(c("a","lower","upper"),function(n)list(ref=vi_ref(n),unit="count")),uncertainty=list(list(id="supplied",target=vi_ref("a"),lower=vi_ref("lower"),upper=vi_ref("upper"),kind="prediction",level=.8)))
u<-vi_prepare_data(d[,c("x","a","lower","upper"),with=FALSE],umeta)
cb<-htmlwidgets::JS("function(p){p=Array.isArray(p)?p[0]:p;return 'units: '+(Array.isArray(p.value)?p.value[1]:p.value);}")
vi_cb<-htmlwidgets::JS("function(p){return 'units: '+p.value.a;}")
handler<-htmlwidgets::JS("function(p){window.__vi_benchmark_click=(window.__vi_benchmark_click||0)+1;}")
polar<-list(animation=FALSE,polar=list(center=list("50%","50%"),radius="70%"),angleAxis=list(type="category",data=list("A","B","C")),radiusAxis=list(type="value"),series=list(list(name="a",type="bar",coordinateSystem="polar",data=list(2,4,6))),tooltip=list(show=TRUE))
saveRDS(list(d=d,d2=d2,g=g,partitions=partitions,meta=meta,meta2=meta2,u=u,polar=polar),file.path(out,"FROZEN_INPUTS.rds"))
# Named constructors need a Mixed convenience; composition-only uses layers directly.
named<-list(
 ordinary=quote(Bar(d,"x","a",metadata=meta)),
 area=quote(Area(d,"x","a",smooth=TRUE,show_symbol=FALSE,opacity=.35,metadata=meta)),
 mixed=quote(Mixed(d,"x",bar="a",line="b",metadata=meta)),
 multi_axis=quote(Mixed(d,"x",bar="a",line="rate",secondary="rate",metadata=meta)),
 independent=quote(Overlay(list(Line(d[,c("x","a"),with=FALSE],"x","a",metadata=meta2),Line(d2,"x","a",metadata=meta2)))),
 grouped=quote(Line(g,"x","a",group="region",metadata=meta2)),
 faceted=quote(Facets(partitions,function(p)Line(p,"x","a",metadata=meta2))),
 uncertainty=quote(Line(u,"x","a",intervals=list(vi_interval("a","supplied",connect=TRUE)))),
 interactions=quote(Line(d,"x","a",zoom=TRUE,show_symbol=TRUE,metadata=meta,controls=vi_controls(on=list(vi_on("click",handler))))),
 dashboard=quote(Facets(list(d,d2),function(p)Bar(p,"x","a",metadata=meta2))),
 callbacks=quote(Bar(d,"x","a",metadata=meta,native=NativeAppearance(tooltip.trigger="item",tooltip.formatter=vi_cb))),
 advanced=quote(Native(polar))
)
layers<-list(
 ordinary=quote(Chart(d,"x",list(Bars("a")),metadata=meta)),
 area=quote(Chart(d,"x",list(Areas("a",smooth=TRUE,show_symbol=FALSE,opacity=.35)),metadata=meta)),
 mixed=quote(Chart(d,"x",list(Bars("a"),Lines("b")),metadata=meta)),
 multi_axis=quote(Chart(d,"x",list(Bars("a"),Lines("rate",axis=1L)),metadata=meta)),
 independent=quote(Chart(d[,c("x","a"),with=FALSE],"x",list(Lines("a"),Lines("a",data=d2)),metadata=meta2)),
 grouped=quote(Chart(g,"x",list(Lines("a")),group="region",metadata=meta2)),
 faceted=quote(Facets(partitions,function(p)Chart(p,"x",list(Lines("a")),metadata=meta2))),
 uncertainty=quote(Chart(u,"x",list(Lines("a")),intervals=list(vi_interval("a","supplied",connect=TRUE)))),
 interactions=quote(Chart(d,"x",list(Lines("a",show_symbol=TRUE)),zoom=TRUE,metadata=meta,controls=vi_controls(on=list(vi_on("click",handler))))),
 dashboard=quote(Facets(list(d,d2),function(p)Chart(p,"x",list(Bars("a")),metadata=meta2))),
 callbacks=quote(Chart(d,"x",list(Bars("a")),metadata=meta,native=NativeAppearance(tooltip.trigger="item",tooltip.formatter=vi_cb))),
 advanced=quote(Native(polar))
)
hybrid<-named;hybrid$mixed<-layers$mixed;hybrid$multi_axis<-layers$multi_axis;hybrid$independent<-layers$independent
# Strong package-native examples. Transitive ECharts option access is labelled later.
ap<-list(
 ordinary=quote(AutoPlots::Bar(d,PreAgg=FALSE,XVar="x",YVar="a",ShowLabels=FALSE)),
 area=quote(AutoPlots::Area(d,PreAgg=FALSE,XVar="x",YVar="a",Smooth=TRUE,ShowSymbol=FALSE,areaStyle.opacity=.35)),
 mixed=quote(echarts4r::e_line(echarts4r::e_data(AutoPlots::Bar(d,PreAgg=FALSE,XVar="x",YVar="a"),d,x),b)),
 multi_axis=quote(echarts4r::e_line(echarts4r::e_data(AutoPlots::Bar(d,PreAgg=FALSE,XVar="x",YVar="a"),d,x),rate,y_index=1)),
 independent=quote(echarts4r::e_line(echarts4r::e_data(AutoPlots::Line(d,PreAgg=FALSE,XVar="x",YVar="a",Smooth=FALSE),d2,x),a,name="second")),
 grouped=quote(AutoPlots::Line(g,PreAgg=FALSE,XVar="x",YVar="a",GroupVar="region",Smooth=FALSE)),
 faceted=quote(AutoPlots::Line(g,PreAgg=FALSE,XVar="x",YVar="a",GroupVar="region",FacetRows=1,FacetCols=2,FacetLevels=c("North","South"),Smooth=FALSE)),
 uncertainty=quote(echarts4r::e_band(echarts4r::e_data(AutoPlots::Line(d,PreAgg=FALSE,XVar="x",YVar="a",Smooth=FALSE),d,x),lower,upper)),
 interactions=quote(echarts4r::e_on(AutoPlots::Line(d,PreAgg=FALSE,XVar="x",YVar="a",MouseScroll=TRUE,Smooth=FALSE,ShowSymbol=TRUE),query="series",handler=handler)),
 dashboard=quote(AutoPlots::display_plots_grid(list(AutoPlots::Bar(d,PreAgg=FALSE,XVar="x",YVar="a"),AutoPlots::Bar(d2,PreAgg=FALSE,XVar="x",YVar="a")),cols=2,selfcontained=FALSE)),
 callbacks=quote(echarts4r::e_tooltip(AutoPlots::Bar(d,PreAgg=FALSE,XVar="x",YVar="a"),formatter=cb)),
 advanced=quote(echarts4r::e_list(AutoPlots::Bar(d,PreAgg=FALSE,XVar="x",YVar="a"),polar))
)
e4<-list(
 ordinary=quote(echarts4r::e_bar(echarts4r::e_charts(d,x),a)),
 area=quote(echarts4r::e_line(echarts4r::e_charts(d,x),a,smooth=TRUE,showSymbol=FALSE,areaStyle=list(opacity=.35))),
 mixed=quote(echarts4r::e_line(echarts4r::e_bar(echarts4r::e_charts(d,x),a),b)),
 multi_axis=quote(echarts4r::e_line(echarts4r::e_bar(echarts4r::e_charts(d,x),a),rate,y_index=1)),
 independent=quote(echarts4r::e_line(echarts4r::e_data(echarts4r::e_line(echarts4r::e_charts(d,x),a),d2,x),a,name="second")),
 grouped=quote(echarts4r::e_line(echarts4r::e_charts(dplyr::group_by(g,region),x),a)),
 faceted=quote(echarts4r::e_facet(echarts4r::e_line(echarts4r::e_charts(dplyr::group_by(g,region),x),a),rows=1,cols=2)),
 uncertainty=quote(echarts4r::e_band(echarts4r::e_line(echarts4r::e_charts(d,x),a),lower,upper)),
 interactions=quote(echarts4r::e_on(echarts4r::e_datazoom(echarts4r::e_line(echarts4r::e_charts(d,x),a,showSymbol=TRUE),type="inside",start=0,end=100),query="series",handler=handler)),
 dashboard=quote(echarts4r::e_arrange(echarts4r::e_bar(echarts4r::e_charts(d,x),a),echarts4r::e_bar(echarts4r::e_charts(d2,x),a),cols=2)),
 callbacks=quote(echarts4r::e_tooltip(echarts4r::e_bar(echarts4r::e_charts(d,x),a),formatter=cb)),
 advanced=quote(echarts4r::e_list(echarts4r::e_charts(),polar))
)
ec<-list(
 ordinary=quote(echarty::ec.init(d[,c("x","a"),with=FALSE],series.param=list(type="bar"))),
 area=quote(echarty::ec.init(d[,c("x","a"),with=FALSE],series.param=list(type="line",smooth=TRUE,showSymbol=FALSE,areaStyle=list(opacity=.35)))),
 mixed=quote(echarty::ec.init(d,series=list(list(type="bar",encode=list(x="x",y="a")),list(type="line",encode=list(x="x",y="b"))))),
 multi_axis=quote(echarty::ec.init(d,yAxis=list(list(type="value"),list(type="value")),series=list(list(type="bar",encode=list(x="x",y="a")),list(type="line",yAxisIndex=2,encode=list(x="x",y="rate"))))),
 independent=quote(echarty::ec.init(preset=FALSE,xAxis=list(type="value"),yAxis=list(type="value"),dataset=list(list(source=as.data.frame(d2)),list(source=as.data.frame(d))),series=list(list(type="line",datasetIndex=2,encode=list(x="x",y="a")),list(type="line",datasetIndex=1,encode=list(x="x",y="a"))))),
 grouped=quote(echarty::ec.init(dplyr::group_by(g,region),series.param=list(type="line"))),
 faceted=quote(htmltools::div(style="display:grid;grid-template-columns:1fr 1fr",Map(function(p,n)echarty::ec.init(p,title=list(text=n),series.param=list(type="line")),partitions,names(partitions)))),
 uncertainty=quote(echarty::ec.init(d[,c("x","a","lower","upper"),with=FALSE],series=c(list(list(type="line",encode=list(x="x",y="a"))),echarty::ecr.band(as.data.frame(d[,c("x","lower","upper"),with=FALSE]),lower="lower",upper="upper",type="stack")))),
 interactions=quote(echarty::ec.init(d[,c("x","a"),with=FALSE],series.param=list(type="line",showSymbol=TRUE),dataZoom=list(type="inside"),on=list(list(event="click",handler=handler)))),
 dashboard=quote(htmltools::div(style="display:grid;grid-template-columns:1fr 1fr",echarty::ec.init(d[,c("x","a"),with=FALSE],series.param=list(type="bar")),echarty::ec.init(d2,series.param=list(type="bar")))),
 callbacks=quote(echarty::ec.init(d[,c("x","a"),with=FALSE],series.param=list(type="bar"),tooltip=list(formatter=cb))),
 advanced=quote(do.call(echarty::ec.init,c(list(preset=FALSE),polar)))
)
# Preserve strongest native alternative recipes and every first failure. No silent retries.
surfaces<-c(vi_api_candidates(),list(AutoPlots=new.env(parent=globalenv()),echarts4r=new.env(parent=globalenv()),echarty=new.env(parent=globalenv())))
recipes<-list(named=named,layers=layers,hybrid=hybrid,AutoPlots=ap,echarts4r=e4,echarty=ec)
precision<-data.table(x=c(1,2,3),a=c(1.0000000000000002,.30000000000000004,-.9999999999999999))
precision_meta<-list(source=list(id="binary64-witness"),units=list(list(ref=vi_ref("a"),unit="arbitrary")))
for(pkg in c("named","hybrid"))recipes[[pkg]]$precision<-quote(Line(precision,"x","a",metadata=precision_meta))
recipes$layers$precision<-quote(Chart(precision,"x",list(Lines("a")),metadata=precision_meta))
recipes$AutoPlots$precision<-quote(AutoPlots::Line(precision,PreAgg=FALSE,XVar="x",YVar="a",Smooth=FALSE))
recipes$echarts4r$precision<-quote(echarts4r::e_line(echarts4r::e_charts(precision,x),a))
recipes$echarty$precision<-quote(echarty::ec.init(precision,series.param=list(type="line")))
selected_surfaces<-strsplit(Sys.getenv("VI_BENCHMARK_SURFACES",""),",",fixed=TRUE)[[1L]]
selected_tasks<-strsplit(Sys.getenv("VI_BENCHMARK_TASKS",""),",",fixed=TRUE)[[1L]]
if(length(selected_surfaces)&&nzchar(selected_surfaces[[1L]]))recipes<-recipes[selected_surfaces]
if(length(selected_tasks)&&nzchar(selected_tasks[[1L]]))recipes<-lapply(recipes,function(r)r[intersect(names(r),selected_tasks)])
results<-list();dir.create(file.path(out,"recipes"));dir.create(file.path(out,"gallery"))
for(pkg in names(recipes))for(task in names(recipes[[pkg]])) {
  key<-paste(pkg,task,sep="-");expr<-recipes[[pkg]][[task]];code<-paste(deparse(expr,width.cutoff=100),collapse="\n")
  writeLines(code,file.path(out,"recipes",paste0(key,".R")))
  # Keep benchmark fixtures outside recipe metrics, and separately report shared setup.
  env<-new.env(parent=surfaces[[pkg]])
  for(n in c("d","d2","g","partitions","meta","meta2","u","cb","vi_cb","handler","polar","precision","precision_meta"))assign(n,unserialize(serialize(get(n),NULL)),env)
  warnings<-character();timing<-numeric();err<-NULL;object<-NULL
  for(i in 1:3) {
    started<-Sys.time();object<-tryCatch(withCallingHandlers(eval(expr,env),warning=function(w){warnings<<-c(warnings,conditionMessage(w));invokeRestart("muffleWarning")}),error=function(e){err<<-conditionMessage(e);NULL});tt<-as.numeric(difftime(Sys.time(),started,units='secs'))
    if(i>1)timing<-c(timing,tt)
    if(!is.null(err))break
  }
  readback<-FALSE;save_error<-NULL
  if(is.null(err))tryCatch({
    saveRDS(object,file.path(out,"gallery",paste0(key,".rds")))
    reopened<-readRDS(file.path(out,"gallery",paste0(key,".rds")))
    if(pkg%in%c("named","layers","hybrid")) {
      a<-vi_trial_widget(object);b<-vi_trial_widget(reopened)
      readback<-identical(a$x,b$x)
      vi_trial_save(reopened,file.path(out,"gallery",paste0(key,".html")))
    }else {
      readback<-identical(serialize(object,NULL),serialize(reopened,NULL))
      if(inherits(reopened,"htmlwidget"))htmlwidgets::saveWidget(reopened,file.path(out,"gallery",paste0(key,".html")),selfcontained=FALSE) else htmltools::save_html(reopened,file.path(out,"gallery",paste0(key,".html")))
    }
  },error=function(e)save_error<<-conditionMessage(e))
  pd<-getParseData(parse(text=code,keep.source=TRUE))
  results[[key]]<-list(package=pkg,task=task,constructed=is.null(err),error=err,save_error=save_error,
    warnings=unique(warnings),readback=readback,elapsed_warm_seconds=timing,
    recipe_characters=nchar(code),recipe_tokens=sum(pd$terminal),recipe_calls=sum(pd$token=="SYMBOL_FUNCTION_CALL"),
    documentation_dependence="author consulted installed formals and official examples; no human trial",discoverability="formal arguments and candidate exported names measured separately; no observed human outcome")
  cat(key,if(is.null(err))"BUILT" else paste("ERROR",err),if(!is.null(save_error))save_error else "","\n")
}
jsonlite::write_json(results,file.path(out,"R_RESULTS_1.json"),auto_unbox=TRUE,pretty=TRUE,null="null",digits=17)
# Actual maintained source inventory: parse ONLY canonical modern file and maintained helpers.
aproot<-"C:/Users/Bizon/Documents/GitHub/AutoPlots/R";inventory<-list()
for(file in setdiff(list.files(aproot,full.names=TRUE),file.path(aproot,"PlotFunctions.R"))) {
  tree<-parse(file)
  for(z in tree)if(is.call(z)&&is.symbol(z[[1]])&&is.symbol(z[[2]])&&as.character(z[[1]])%in%c("<-","=")&&length(z)==3L&&is.call(z[[3]])&&identical(z[[3]][[1]],as.name("function"))) {
    f<-z[[3]];inventory[[paste(basename(file),as.character(z[[2]]),sep=":")]]<-list(file=basename(file),function_name=as.character(z[[2]]),arguments=names(f[[2]]),defaults=vapply(as.list(f[[2]]),function(v)paste(deparse(v),collapse=" "),""))
  }
}
jsonlite::write_json(inventory,file.path(out,"AUTOPLOTS_MAINTAINED_SIGNATURES.json"),auto_unbox=TRUE,pretty=TRUE,null="null")
session<-list(r=R.version.string,platform=R.version$platform,libPaths=.libPaths(),versions=lapply(c("VisualizationIntelligence","AutoPlots","echarts4r","echarty","data.table","htmlwidgets","data.tree"),function(p)list(package=p,version=as.character(packageVersion(p)),path=find.package(p))))
jsonlite::write_json(session,file.path(out,"R_RUNTIME.json"),auto_unbox=TRUE,pretty=TRUE)
