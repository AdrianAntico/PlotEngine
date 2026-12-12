# Source-development or installed namespace inventory; no chart qualification.
args<-commandArgs(trailingOnly=TRUE)
if(length(args)!=3L)stop('Usage: audit_plotengine_formals.R source|installed absolute-source-root absolute-output-json')
if(args[[1]]=='source')pkgload::load_all(args[[2]],helpers=FALSE,quiet=TRUE) else library(PlotEngine)
authority<-get('.pe_authority',asNamespace('PlotEngine'))()
constructors<-names(authority$public_api$constructors)
records<-lapply(constructors,function(name){f<-getExportedValue('PlotEngine',name);list(formals=names(formals(f)),body=paste(deparse(base::body(f),width.cutoff=500L),collapse='\n'))})
names(records)<-constructors
jsonlite::write_json(list(mode=args[[1]],package=as.character(packageVersion('PlotEngine')),constructors=records),args[[3]],auto_unbox=TRUE,pretty=TRUE)
