# Rscript dev/tools/execute_plotengine_atlas.R OUTPUT EXAMPLES [themes]
# R_LIBS_USER must select the isolated installed package and dependencies.
library(PlotEngine)
library(data.table)
args<-commandArgs(trailingOnly=TRUE)
stopifnot(length(args)>=2L)
out<-normalizePath(args[[1L]],mustWork=FALSE)
themes<-length(args)>2L&&identical(args[[3L]],"themes")
lifecycle<-length(args)>2L&&identical(args[[3L]],"lifecycle")
root<-if(themes)file.path(args[[2L]],"themes") else if(lifecycle)file.path(args[[2L]],"lifecycle") else args[[2L]]
dir.create(out,recursive=TRUE,showWarnings=FALSE)
rows<-jsonlite::fromJSON(file.path(root,"MANIFEST.json"),simplifyVector=FALSE)
records<-list()
for(row in rows) {
 slug<-if(is.null(row$slug))row$theme else row$slug
 source<-file.path(root,paste0(slug,".R"))
 r<-tryCatch({
  e<-new.env(parent=globalenv());sink(file.path(out,paste0(slug,".log")))
  tryCatch(sys.source(source,envir=e),finally=sink())
  for(stage in if(themes)"theme" else if(lifecycle&&slug=="world")"minimal" else c("minimal","customized")) {
   chart<-e[[if(stage=="customized")"customized" else "chart"]]
   path<-file.path(out,paste(slug,stage,sep="-"))
   Save(chart,paste0(path,".rds"));opened<-Open(paste0(path,".rds"))
   stopifnot(identical(PlotOption(opened),PlotOption(chart)))
   Export(opened,path)
  }
  list(id=slug,status="PASS",source_sha256=digest::digest(file=source,algo="sha256"))
 },error=function(e)list(id=slug,status="FAIL",error=conditionMessage(e)))
 records[[length(records)+1L]]<-r;cat(slug,r$status,if(!is.null(r$error))r$error else "","\n")
}
jsonlite::write_json(list(package=find.package("PlotEngine"),version=as.character(packageVersion("PlotEngine")),R=R.version.string,records=records,native_browser_verification="separate required step"),file.path(out,"EXECUTION.json"),pretty=TRUE,auto_unbox=TRUE)
if(any(vapply(records,function(r)r$status!="PASS",logical(1))))quit(status=1L)
