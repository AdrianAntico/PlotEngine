source('bootstrap.R')
for(i in c('survey','probability')) {r<-vi_discover(intent=i,compact=FALSE,executable=TRUE);cat('\n',i,'\n');str(r,max.level=7);saveRDS(r,paste0(i,'-discovery.rds'))}
