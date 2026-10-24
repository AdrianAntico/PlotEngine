# Installed-consumer regression checks for the selected public API.
# Run: Rscript final-integration-controls.R INSTALLED_LIBRARY DEPENDENCY_LIBRARY OUTPUT
# These are qualification probes, not a new shared package contract.
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==3L, !dir.exists(args[[3L]]))
.libPaths(c(args[[1L]],args[[2L]],.libPaths()))
dir.create(args[[3L]],recursive=TRUE)
library(VisualizationIntelligence)
scalar_object <- list(bad=12)
checks <- list(
 root_numeric=list(input=list(textStyle=list(fontSize=12)),expected="success"),
 nested_numeric=list(input=list(xAxis=list(list(axisLabel=list(fontSize=12)))),expected="success"),
 scalar_index=list(input=list(dataZoom=list(list(type="slider",xAxisIndex=0L))),expected="success"),
 singleton_index=list(input=list(dataZoom=list(list(type="slider",xAxisIndex=list(0L)))),expected="success_array"),
 multiple_indexes=list(input=list(dataZoom=list(list(type="slider",xAxisIndex=c(0L,1L)))),expected="success_array"),
 existing_zoom_helper=list(input=vi_zoom_options(),expected="success_array"),
 root_numeric_object=list(input=list(textStyle=list(fontSize=scalar_object)),expected="refuse"),
 nested_numeric_object=list(input=list(xAxis=list(list(axisLabel=list(fontSize=scalar_object)))),expected="refuse"))
saveRDS(checks,file.path(args[[3L]],"FROZEN_CONTROLS.rds"))
results <- list();actual <- list()
record <- function(name,code,predicate=function(x)TRUE) {
 value<-tryCatch(force(code),error=identity)
 actual[[name]]<<-value
 pass<-isTRUE(predicate(value))
 results[[name]]<<-list(pass=pass,error=if(inherits(value,"error"))conditionMessage(value) else NULL)
}
for(name in names(checks)) {
 case<-checks[[name]]
 record(name,vi_resolve_config(user=case$input,allow_unknown=TRUE),function(x) {
  if(case$expected=="refuse")return(inherits(x,"error")&&grepl("CONFIG_INVALID",conditionMessage(x),fixed=TRUE))
  if(inherits(x,"error"))return(FALSE)
  if(case$expected=="success_array") {
   json<-jsonlite::toJSON(x$option,auto_unbox=TRUE,null="null",digits=NA)
   expected<-if(name=="multiple_indexes")'"xAxisIndex":[0,1]' else '"xAxisIndex":[0]'
   return(grepl(expected,json,fixed=TRUE))
  }
  if(name=="root_numeric")return(identical(x$option$textStyle$fontSize,12))
  if(name=="nested_numeric")return(identical(x$option$xAxis[[1]]$axisLabel$fontSize,12))
  TRUE
 })
}
record("precedence",vi_resolve_config(user=list(textStyle=list(fontSize=16)),
 theme=vi_config_theme(option=list(textStyle=list(fontSize=14))),
 defaults=list(textStyle=list(fontSize=12))),function(x)!inherits(x,"error")&&identical(x$option$textStyle$fontSize,16))
record("explicit_null",vi_resolve_config(user=list(backgroundColor=vi_null()),defaults=list(backgroundColor="#ffffff")),
 function(x)!inherits(x,"error")&&"backgroundColor"%in%names(x$option)&&is.null(x$option$backgroundColor))
record("explicit_clear",vi_resolve_config(user=list(backgroundColor=vi_clear()),defaults=list(backgroundColor="#ffffff")),
 function(x)!inherits(x,"error")&&!"backgroundColor"%in%names(x$option))
record("explicit_replace",vi_resolve_config(user=list(legend=vi_replace(list(show=FALSE))),defaults=list(legend=list(show=TRUE,top=30))),
 function(x)!inherits(x,"error")&&identical(x$option$legend$show,FALSE)&&is.null(x$option$legend$top))
d<-data.table::data.table(x=c("A","B"),v=c(2,4))
record("public_zoom",vi_create(d,"x","v",config=vi_config(zoom=TRUE)),
 function(x)!inherits(x,"error")&&length(vi_plot_option(x)$dataZoom)==2L)
record("public_disabled_zoom",vi_create(d,"x","v",config=vi_config(zoom=FALSE)),
 function(x)!inherits(x,"error")&&is.null(vi_plot_option(x)$dataZoom))
record("raw_input_retained",{
 before<-serialize(d,NULL);x<-vi_create(d,"x","v");list(same=identical(before,serialize(d,NULL)),chart=x)
},function(x)!inherits(x,"error")&&x$same)
record("scientific_readback",{
 dat<-data.table::data.table(x=c("A","A","B"),g=c("N","N","S"),v=c(2,4,8))
 x<-vi_create(dat,"x","v",type="line",group="g",mode="aggregate",method="mean",missing="reject")
 f<-file.path(args[[3L]],"summary.rds");saveRDS(x,f);r<-readRDS(f)
 list(values=r$prepared$data$v,metadata_same=identical(x$prepared$metadata,r$prepared$metadata),option_same=identical(vi_plot_option(x),vi_plot_option(r)))
},function(x)!inherits(x,"error")&&identical(x$values,c(3,8))&&x$metadata_same&&x$option_same)
saveRDS(actual,file.path(args[[3L]],"ACTUAL.rds"))
jsonlite::write_json(list(scope="Installed selected-API consumer regressions; no release qualification from this script alone",version=as.character(packageVersion("VisualizationIntelligence")),library=normalizePath(find.package("VisualizationIntelligence")),results=results,passed=sum(vapply(results,`[[`,logical(1),"pass")),total=length(results)),file.path(args[[3L]],"RESULTS.json"),pretty=TRUE,auto_unbox=TRUE,null="null")
cat(sum(vapply(results,`[[`,logical(1),"pass")),"/",length(results),"controls pass\n")
if(!all(vapply(results,`[[`,logical(1),"pass")))quit(status=1)
