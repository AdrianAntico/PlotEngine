args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));out<-args[[2]]
library(VisualizationIntelligence);library(data.table)
dir.create(out,recursive=TRUE,showWarnings=FALSE)
d<-as.data.table(jsonlite::fromJSON('tools/visual_quality/cross-family-data.json'))
for(nm in c('parallel','parallel_sparse','parallel_group','parallel_long'))for(design in c('default','journal','aurora')) {
 part<-if(nm %in% c('parallel_sparse','parallel_long'))d[1:8] else d
 a<-list(data=part,variables=paste0('x',1:6),id='id',height=560)
 if(nm=='parallel_group')a$group<-'cohort'
 if(nm=='parallel_long')a$labels<-paste('Supplied station',1:6)
 if(design!='default')a$design<-design
 chart<-do.call(Parallel,a)
 htmlwidgets::saveWidget(vi_render(chart),file.path(out,paste0(nm,'_',if(design=='default')'None' else design,'.html')),selfcontained=FALSE)
}
cat('R parallel fixtures rendered\n')

compositions<-data.table(a=c(.7,.2,.1),b=c(.2,.5,.3),c=c(.1,.3,.6))
vectors<-data.table(x=c(0,1,2),y=c(0,1,0),xe=c(1,2,1),ye=c(1,0,-1))
surface<-data.table(x=c(0,1,0,1),y=c(0,0,1,1),z=c(2,4,1,3))
charts<-list(ternary=Ternary(compositions,"a","b","c"),vectors=Vectors(vectors,"x","y","xe","ye"),surfaceviews=SurfaceViews(surface,"x","y","z"))
for(nm in names(charts))if(inherits(charts[[nm]],"vi_board"))htmltools::save_html(charts[[nm]],file.path(out,paste0(nm,".html"))) else htmlwidgets::saveWidget(vi_render(charts[[nm]]),file.path(out,paste0(nm,".html")),selfcontained=FALSE)
