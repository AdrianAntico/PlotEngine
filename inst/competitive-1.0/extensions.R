# Supported ECharts/htmlwidgets extension-point demonstrations, not a new renderer.
# Identity projection proves lifecycle/registration only; it is not a new analytic.
args<-commandArgs(TRUE);root<-normalizePath(args[1],winslash="/");out<-normalizePath(args[2],winslash="/")
.libPaths(c(file.path(dirname(out),"R_LIB"),"C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/VisualizationIntelligence-0.3.0-Codex/check-317515b/VisualizationIntelligence.Rcheck","C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/Weekly-Product-Release-4/runtime-candidate/library",.libPaths()))
extra_libraries<-Sys.getenv(c("VI_BACKEND_LIBRARY","VI_COMPETITOR_CURRENT_LIBRARY","VI_COMPETITOR_LIBRARY","VI_DEPENDENCY_LIBRARY"));.libPaths(c(extra_libraries[nzchar(extra_libraries)],.libPaths()))
library(VisualizationIntelligence)
dir.create(file.path(out,"gallery"),showWarnings=FALSE);bundle<-file.path(out,"bundle");dir.create(bundle,showWarnings=FALSE)
js<-"(function(e){if(window.__vi_trial_extension)return;e.registerTransform({type:'viTrial:identity',transform:function(p){return {data:p.upstream.cloneRawData()};}});window.__vi_trial_extension={version:'1.0.0',transform:'viTrial:identity'};})(echarts);"
writeLines(js,file.path(bundle,"vi-trial-extension.js"))
dep<-htmltools::htmlDependency("vi-trial-extension","1.0.0",src=c(file=bundle),script="vi-trial-extension.js",all_files=FALSE)
identity<-list(animation=FALSE,title=list(text="Registered identity transform",subtext="Extension lifecycle witness; no scientific estimator"),xAxis=list(type="value"),yAxis=list(type="value"),dataset=list(list(dimensions=list("x","a"),source=list(list(1,2),list(2,4),list(3,6))),list(transform=list(type="viTrial:identity"))),series=list(list(type="line",datasetIndex=1L,encode=list(x="x",y="a"))))
custom<-list(animation=FALSE,title=list(text="Supplied range component",subtext="Supplied endpoints; geometry only, no fitted interval"),xAxis=list(type="value"),yAxis=list(type="value"),series=list(list(type="custom",encode=list(x=0L,y=list(1L,2L)),data=list(list(1,1,3),list(2,2,6),list(3,3,9)),renderItem=htmlwidgets::JS("function(p,a){var l=a.coord([a.value(0),a.value(1)]),h=a.coord([a.value(0),a.value(2)]);return {type:'line',shape:{x1:l[0],y1:l[1],x2:h[0],y2:h[1]},style:{stroke:'#1763b1',lineWidth:4}};}"))))
results<-list()
for(name in c("identity","custom")) {
 option<-get(name);before<-serialize(option,NULL)
 resolved<-tryCatch(vi_resolve_config(user=option),error=function(e)e)
 # Current integration requires full resolver acceptance; historical raw diagnostics remain in evidence.
 if(inherits(resolved,"error"))stop(conditionMessage(resolved))
 widget<-vi_render(vi_chart(resolved$option));if(name=="identity")widget$dependencies<-c(widget$dependencies,list(dep))
 saveRDS(widget,file.path(out,"gallery",paste0("extension-",name,".rds")))
 reopened<-readRDS(file.path(out,"gallery",paste0("extension-",name,".rds")))
 stopifnot(identical(before,serialize(option,NULL)),identical(widget$x,reopened$x))
 htmlwidgets::saveWidget(reopened,file.path(out,"gallery",paste0("extension-",name,".html")),selfcontained=FALSE)
 results[[name]]<-list(resolver_accepted=!inherits(resolved,"error"),resolver_error=if(inherits(resolved,"error"))conditionMessage(resolved) else NULL,readback=TRUE,scope="complete native resolver then owner renderer; static extension lifecycle only")
}
jsonlite::write_json(results,file.path(out,"EXTENSION_RESULTS.json"),pretty=TRUE,auto_unbox=TRUE,null="null")
