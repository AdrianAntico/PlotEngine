args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));library(VisualizationIntelligence);library(data.table)
root<-'.qualification/v4/browser/composition/r';dir.create(root,recursive=TRUE,showWarnings=FALSE)
d<-data.table(x=c(1,2,3,1,2,3),y=c(2,5,3,4,2,6),z=c(200,500,300,400,200,600),cohort=rep(c('North','South'),each=3))
charts<-setNames(lapply(c('grid','tabs','sections'),function(mode)Lines(d,'x','y',group='cohort',display=mode,layers=list(vi_layer('z','bar',axis='right',name='Volume')),secondary_label='Volume (L)',theme='journal')),c('grid','tabs','sections'))
charts$nested<-Display(main=charts$tabs,side=charts$sections,layout=c('main main side'),design='journal')
for(name in names(charts)) {
 path<-file.path(root,paste0(name,'.rds'));vi_save(charts[[name]],path,overwrite=TRUE);chart<-vi_open(path)
 htmltools::save_html(chart,file.path(root,paste0(name,'.html')))
}
