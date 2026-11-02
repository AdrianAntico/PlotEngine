args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));out<-args[[2]]
library(VisualizationIntelligence);library(data.table)
dir.create(out,recursive=TRUE,showWarnings=FALSE)
variables<-c('Quality','Reliability','Delivery','Capacity')
charts<-list(
 radar=Radar(data.table(Quality=c(82,65),Reliability=c(71,92),Delivery=c(94,68),Capacity=c(60,85),label=c('North','South')),variables,setNames(rep(list(c(0,100)),4),variables),label='label'),
 calendar=Calendar(data.table(day=c('2026-01-02','2026-01-05','2026-01-12','2026-02-03','2026-02-18','2026-03-02','2026-03-14'),value=c(12,18,NA,31,22,8,27)),'day','value'),
 tree=Tree(data.table(id=c('root','n','s','a','b','c','d'),parent=c(NA,'root','root','n','n','s','s'),label=c('Operations','North','South','Research','Delivery','Research','Delivery'),value=c(NA,12,-2,4,8,-3,1)),label='label',value='value'),
 bar3d=Bar3D(data.table(x=c(0,1,2,0,1,2),y=c(0,0,0,1,1,1),z=c(3,-2,5,4,2,-1)),'x','y','z'))
for(nm in names(charts))for(design in c('nocturne','journal')) {
 chart<-if(design=='nocturne')charts[[nm]] else vi_customize(charts[[nm]],theme=design)
 htmlwidgets::saveWidget(vi_render(chart),file.path(out,paste0(nm,'-',design,'.html')),selfcontained=FALSE)
 jsonlite::write_json(chart$option,file.path(out,paste0(nm,'-',design,'.json')),auto_unbox=TRUE,null='null')
}
cat('Installed R fixtures:',find.package('VisualizationIntelligence'),'\n')
