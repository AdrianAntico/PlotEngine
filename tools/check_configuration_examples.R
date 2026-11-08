# Parse executable R programs; this is not regex-only source lint.
args<-commandArgs(TRUE)
root<-if(length(args))args[[1L]]else normalizePath('.')
s<-jsonlite::read_json(file.path(root,'inst/schema/echarts-option-6.1.0.json'))
interface<-s$public_api$interface
fields<-c(stats::setNames(interface$constructors,paste0(toupper(substr(names(interface$constructors),1,1)),substring(names(interface$constructors),2),'Params')),interface$operations)
issues<-character();calls<-0L
visit<-function(x,file) {
 if(!is.call(x))return(invisible(NULL))
 head<-if(is.symbol(x[[1]]))as.character(x[[1]])else if(is.call(x[[1]])&&as.character(x[[1]][[1]])=='::')as.character(x[[1]][[3]])else ''
 values<-as.list(x)[-1L];n<-names(values);if(is.null(n))n<-rep('',length(values))
 fs<-fields[[head]]
 for(j in seq_along(values)) {
  if(identical(values[[j]],quote(expr=)))next
  v<-values[[j]];f<-fs[[n[j]]]
  if(!is.null(f)&&identical(f$kind,'params')&&is.call(v)&&identical(v[[1]],as.name('list')))issues<<-c(issues,paste(file,head,n[j],'anonymous configuration list'))
  if(n[j]=='guide'&&is.call(v)&&identical(v[[1]],as.name('list')))issues<<-c(issues,paste(file,'obsolete guide mapping'))
  if(head=='DataZoomParams'&&nzchar(n[j])&&!n[j]%in%c('inside','slider','ComponentsParams'))issues<<-c(issues,paste(file,'obsolete DataZoomParams',n[j]))
  if(!identical(v,quote(expr=)))visit(v,file)
 }
 calls<<-calls+1L
}
files<-list.files(file.path(root,'inst/examples/plotengine'),pattern='\\.R$',full.names=TRUE,recursive=TRUE)
for(file in files)for(expr in parse(file=file,keep.source=FALSE))visit(expr,substring(file,nchar(root)+2L))
output<-list(parsed_files=length(files),calls=calls,issues=issues)
cat(jsonlite::toJSON(output,auto_unbox=TRUE,pretty=TRUE),'\n')
if(length(args)>1L)jsonlite::write_json(output,args[[2L]],pretty=TRUE,auto_unbox=TRUE)
if(length(issues))quit(status=1)
