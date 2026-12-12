args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));out<-args[[2]]
library(AutoPlots);library(data.table)
dir.create(out,recursive=TRUE,showWarnings=FALSE)
d<-as.data.table(jsonlite::fromJSON('dev/tools/visual_quality/cross-family-data.json'))
for(nm in c('parallel','parallel_sparse'))for(theme in c('dark','royal','chatgpt')) {
 part<-if(nm=='parallel_sparse')d[1:8] else d
 chart<-AutoPlots::Parallel(part,CorrVars=paste0('x',1:6),Height=560,Theme=theme)
 htmlwidgets::saveWidget(chart,file.path(out,paste0(nm,'_',theme,'.html')),selfcontained=FALSE)
 jsonlite::write_json(chart$x$opts,file.path(out,paste0(nm,'_',theme,'-options.json')),auto_unbox=TRUE,pretty=TRUE)
}
