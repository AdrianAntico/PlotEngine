# Execute the same typed samples through actual exported R constructors.
# This is constructor admission/readback, not native ECharts or browser coverage.
args<-commandArgs(trailingOnly=TRUE)
if(length(args)!=4L)stop('Usage: audit_plotengine_r_roundtrip.R source|installed root cases.json results.json')
if(args[[1L]]=='source')pkgload::load_all(args[[2L]],helpers=FALSE,quiet=TRUE) else library(PlotEngine)
input<-jsonlite::read_json(args[[3L]],simplifyVector=FALSE)
ns<-asNamespace('PlotEngine');native<-get('.pe_native',ns)
decode<-function(d) {
 switch(d$kind,
  null=NULL,
  scalar=d$value,
  date=as.Date(substr(d$value,1L,10L)),
  javascript=htmlwidgets::JS(d$value),
  array=unname(lapply(d$values,decode)),
  record={out<-lapply(d$values,decode);if(!length(out))names(out)<-character();out},
  configuration=do.call(getExportedValue('PlotEngine',d$constructor),lapply(d$values,decode)),
  stop('Unknown audit sample kind'))
}
results<-lapply(input$cases,function(case) {
 failure<-NULL
 tryCatch({
  value<-decode(case$input);values<-if(case$constructor=='SeriesStyle')list(series='audit') else list()
  values[case$property]<-list(value)
  config<-do.call(getExportedValue('PlotEngine',case$constructor),values)
  actual<-native(config)
  if(isTRUE(case$target)) {
   if(case$property%in%names(actual))stop('Native output unexpectedly retains a selector')
  } else {
   for(part in unlist(case$native_path)) {
    if(!is.list(actual)||!part%in%names(actual))stop('Native output lacks mapped path')
    actual<-actual[[part]]
   }
   expected<-native(value)
   if(!identical(actual,expected))stop('Native output differs from the supplied typed value')
  }
 },error=function(e)failure<<-conditionMessage(e))
 list(id=case$id,status=if(is.null(failure))'passed' else 'runtime_failure',failure=failure,native_execution='not executed')
})
status<-vapply(results,`[[`,'','status')
failed<-Filter(function(r)r$status!='passed',results)
causes<-if(length(failed))sort(table(vapply(failed,function(r)sub('^[^ ]+ ','',r$failure),'')),decreasing=TRUE) else integer()
report<-list(mode=args[[1L]],schema_sha256=input$schema_sha256,scope=input$scope,mapping_count=length(results),passed=sum(status=='passed'),failed=length(failed),root_causes=as.list(causes),rows=results,complete=FALSE)
jsonlite::write_json(report,args[[4L]],auto_unbox=TRUE,pretty=TRUE,null='null')
cat(sprintf('R constructor roundtrips: %d passed; %d failed; %d total\n',report$passed,report$failed,report$mapping_count))
