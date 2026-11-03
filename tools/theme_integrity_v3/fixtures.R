args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()))
library(VisualizationIntelligence);library(data.table)
root<-args[[2]];dir.create(root,recursive=TRUE,showWarnings=FALSE)
d<-data.table(x=c(0,1,0,1),y=c(0,0,1,1),z=c(0,1,2,3),path='A',xe=c(1,2,1,2),ye=c(1,1,2,2),ze=c(1,2,3,4))
cases<-list(surface=Surface3D(d,'x','y','z',zlim=c(-1,3),z_formatter='{value} m'),
 points=vi_points_3d(d,'x','y','z',zlim=c(-1,3)),
 path=vi_path_3d(d,'x','y','z','path',zlim=c(-1,3)),
 vectors=vi_vectors_3d(d,'x','y','z','xe','ye','ze',zlim=c(-1,4)))
rows<-list()
for(family in names(cases))for(theme in c('nocturne','studio','editorial')) {
 name<-paste(family,theme,sep='-')
 rows[[name]]<-tryCatch({
  a<-cases[[family]];b<-vi_design_apply(a,theme)
  b<-vi_customize(b,z_label='Supplied depth (m)',font_family='Georgia')
  b<-vi_design_apply(b,theme)
  axes<-VisualizationIntelligence:::.vi_config_components(b$option$zAxis3D)
  stopifnot(length(axes)==1,axes[[1]]$min==-1)
  stopifnot(identical(lapply(a$option$series,function(s)s$data),lapply(b$option$series,function(s)s$data)))
  file<-file.path(root,paste0(name,'.rds'));vi_save(b,file,overwrite=TRUE);b<-vi_open(file)
  vi_export(b,file.path(root,name));list(status='passed',axis=axes)
 },error=function(e)list(status='failed',error=conditionMessage(e)))
}
dates<-data.table(date=as.Date('2026-01-01')+0:7,value=c(2,4,3,7,5,6,4,8))
for(theme in c('nocturne','studio','editorial')) {
 chart<-Lines(dates,'date','value',theme=theme,title='Supplied daily observations',height=600)
 vi_export(chart,file.path(root,paste0('dates-',theme)))
 rows[[paste0('dates-',theme)]]<-list(gap=vi_plot_option(chart)$xAxis$nameGap)
}
board<-Display(main=vi_design_apply(cases$surface,'nocturne'),side=vi_design_apply(cases$points,'studio'),layout=c('main main side'))
vi_save(board,file.path(root,'board.rds'),overwrite=TRUE);vi_export(vi_open(file.path(root,'board.rds')),file.path(root,'board'))
jsonlite::write_json(rows,file.path(root,'results.json'),auto_unbox=TRUE,pretty=TRUE)
