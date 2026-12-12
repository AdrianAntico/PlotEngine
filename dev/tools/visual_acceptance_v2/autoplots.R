args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));library(AutoPlots);library(data.table)
root<-'.qualification/v2/browser/autoplots';dir.create(root,recursive=TRUE,showWarnings=FALSE)
d<-as.data.table(jsonlite::fromJSON('dev/tools/visual_acceptance/parallel-data.json'))
for(theme in c('dark','royal','chatgpt')) {
 chart<-AutoPlots::Parallel(d,CorrVars=names(d)[1:10],Height=650,Theme=theme)
 htmlwidgets::saveWidget(chart,file.path(root,paste0('parallel-',theme,'.html')),selfcontained=FALSE)
 jsonlite::write_json(chart$x$opts,file.path(root,paste0('parallel-',theme,'.json')),auto_unbox=TRUE)
}
