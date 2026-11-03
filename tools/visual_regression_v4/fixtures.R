args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));library(VisualizationIntelligence);library(data.table)
out<-'.qualification/v4/browser/r';dir.create(out,recursive=TRUE,showWarnings=FALSE)
d<-data.table(id=1:12,x=1:12,temperature=c(12,14,16,13,15,18,17,20,18,16,15,19),volume=c(1200,1400,1300,1700,1800,2100,1900,1600,2200,2400,1900,2500))
for(theme in c('nocturne','studio','editorial','journal'))for(mark in c('line','bar','area')) {
 z<-Lines(d,'x','temperature',layers=list(vi_layer('volume',mark,axis='right',name='Volume')),secondary_label='Volume (L)',theme=theme,height=600)
 htmlwidgets::saveWidget(vi_render(z),file.path(out,paste0('axis-',theme,'-',mark,'.html')),selfcontained=FALSE,libdir='assets')
}
d<-as.data.table(jsonlite::fromJSON('tools/visual_acceptance/parallel-data.json'))
z<-Parallel(d,names(d)[1:10],group='cohort',height=650)
htmlwidgets::saveWidget(vi_render(z),file.path(out,'parallel-dense.html'),selfcontained=FALSE,libdir='assets')
z<-Parallel(d,names(d)[1:10],height=650)
htmlwidgets::saveWidget(vi_render(z),file.path(out,'parallel-comparison.html'),selfcontained=FALSE,libdir='assets')
