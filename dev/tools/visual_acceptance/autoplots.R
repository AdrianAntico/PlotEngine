args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));out<-args[[2]]
library(AutoPlots);library(data.table)
d<-as.data.table(jsonlite::fromJSON('dev/tools/visual_acceptance/parallel-data.json'));fields<-names(d)[1:10]
dir.create(out,recursive=TRUE,showWarnings=FALSE)
for(n in c(6,10))for(theme in c('dark','royal','chatgpt')){
 c<-AutoPlots::Parallel(d,CorrVars=fields[1:n],Height=600,Theme=theme)
 htmlwidgets::saveWidget(c,file.path(out,paste0('parallel-',n,'-',theme,'.html')),selfcontained=FALSE)
 jsonlite::write_json(c$x$opts,file.path(out,paste0('parallel-',n,'-',theme,'.json')),auto_unbox=TRUE)
}
