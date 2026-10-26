source('bootstrap.R')
for(id in c('ranking','measurement','structural')) {o<-readRDS(paste0(id,'-final-retained.rds'));cat(id,'\n');for(p in o$panels) {str(p$widget$x,max.level=2)}}
