source('bootstrap.R')
f<-load_inputs('forecast');print(f$series[,.(rows=.N,regimes=paste(unique(regime),collapse=',')),by=scenario]);print(f$sigma_limits)
d<-load_inputs('decision');print(d$selections);print(d$states[c(1,.N)]);print(vapply(d,function(x)sum(is.na(x)),integer(1)))
n<-load_inputs('network');print(n$edges);print(n$reach);print(n$betweenness)
for(id in c('forecast','decision','network')) for(stage in c('initial','final')) {h<-readLines(paste0(id,'-',stage,'-html/index.html'),warn=FALSE);cat(id,stage,'HTML bytes',sum(nchar(h)),'widget payload',any(grepl('application/json',h,fixed=TRUE)),'\n')}
