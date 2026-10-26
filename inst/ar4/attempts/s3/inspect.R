source('bootstrap.R')
f<-load_inputs('forecast'); d<-load_inputs('decision'); n<-load_inputs('network')
print(unique(f$series[,.(scenario,regime)])); print(f$sigma_limits); print(d$selections); print(d$states[c(1,.N)]); print(unique(n$trajectory[,.(scenario,time)])); print(n$reach); print(n$betweenness); print(n$edges)
for(p in c('forecast-initial','decision-initial','network-initial','forecast-final','decision-final','network-supported-final')) {
 h<-file.path(paste0(p,'-html'),'index.html'); txt<-paste(readLines(h,warn=FALSE),collapse='\n'); obj<-readRDS(paste0(p,'-retained.rds'))
 cat('ARTIFACT',p,'html bytes',file.info(h)$size,'panels',length(obj$panels),'script tags',grepl('<script',txt,fixed=TRUE),'\n')
}
