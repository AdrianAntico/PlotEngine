source('bootstrap.R')
for(id in c('ranking','measurement','structural')){cat('\nROUTE ',id,'\n');d<-vi_discover(intent=paste(id,'package returns'),compact=FALSE,executable=TRUE);dput(unclass(d))}
