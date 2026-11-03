args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()))
library(VisualizationIntelligence);library(data.table)
root<-'.qualification/v4/browser/scientific/r';dir.create(root,recursive=TRUE,showWarnings=FALSE)
cases<-list(
 ternary=Ternary(data.table(a=c(.7,.2,.1),b=c(.2,.5,.3),c=c(.1,.3,.6)),'a','b','c'),
 vectors=Vectors(data.table(x=c(0,1,2),y=c(0,1,0),xe=c(1,2,1),ye=c(1,0,-1)),'x','y','xe','ye'),
 surfaceviews=SurfaceViews(data.table(x=c(0,1,0,1),y=c(0,0,1,1),z=c(2,4,1,3)),'x','y','z'),
 chord=Chord(data.table(id=c('North','East','West')),data.table(source=c('North','East','West','North'),target=c('East','West','North','West'),value=c(12,7,9,4))))
rows<-list()
for(family in names(cases))for(theme in c('nocturne','studio','editorial','journal')) {
 row<-list(family=family,theme=theme,constructor='passed',pixel='uninspected')
 tryCatch({
  styled<-vi_customize(cases[[family]],theme=theme)
  if(theme%in%c('nocturne','studio','editorial','journal')) {
   target<-file.path(root,paste0(family,'__',theme,'.html'))
   if(inherits(styled,c('vi_board','vi_tabs','vi_sections')))htmltools::save_html(styled,target) else htmlwidgets::saveWidget(vi_render(styled),target,selfcontained=FALSE,libdir='assets')
  }
 },error=function(e){row$constructor<<-'failed';row$error<<-conditionMessage(e)})
 rows[[length(rows)+1L]]<-row
}
jsonlite::write_json(rows,file.path(root,'matrix.json'),auto_unbox=TRUE,pretty=TRUE)
