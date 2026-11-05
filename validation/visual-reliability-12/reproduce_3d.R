library(PlotEngine)
library(data.table)
E<-normalizePath(commandArgs(trailingOnly=TRUE)[[1]],mustWork=TRUE)
d<-data.table(x=c(-0,1,0,1),y=c(0,0,1,1),z=c(1.0000000000000002,2,3,4))
for(family in c('Points3D','Surface3D','Bar3D')){
 c<-getExportedValue('PlotEngine',family)(d,x='x',y='y',z='z',height=520);path<-file.path(E,paste0(family,'-final.rds'));Save(c,path);Export(Open(path),file.path(E,paste0('final-R-',family)))
}
