args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));out<-args[[2]]
library(VisualizationIntelligence);library(data.table)
d<-as.data.table(jsonlite::fromJSON('tools/visual_acceptance/parallel-data.json'));fields<-names(d)[1:10]
dir.create(out,recursive=TRUE,showWarnings=FALSE)
for(n in c(6,10))for(grouped in c(FALSE,TRUE)) {
 a<-list(d,fields[1:n],id='id',height=600);if(grouped)a$group<-'cohort'
 c<-do.call(Parallel,a);key<-paste0('parallel-',n,'-',as.integer(grouped))
 htmlwidgets::saveWidget(vi_render(c),file.path(out,paste0(key,'.html')),selfcontained=FALSE)
 vi_save(c,file.path(out,paste0(key,'.rds')),overwrite=TRUE);reopened<-vi_open(file.path(out,paste0(key,'.rds')))
 stopifnot(identical(c$option$dataset,reopened$option$dataset))
 vi_save(reopened,file.path(out,paste0('export-',n,'-',as.integer(grouped),'.html')),overwrite=TRUE)
}
for(mode in c('grid','tabs','sections')) {
 c<-Parallel(d,fields[1:6],group='cohort',display=mode,height=500)
 htmltools::save_html(c,file.path(out,paste0(mode,'.html')))
}
cat(find.package('VisualizationIntelligence'),'\n')
