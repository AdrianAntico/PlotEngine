source('bootstrap.R')
for(id in c('ranking','measurement','structural')){
 cat('\nINSPECT ',id,'\n');s<-readRDS(paste0(id,'-final-spec.rds'));obj<-readRDS(paste0(id,'-final-retained.rds'));str(obj,max.level=2); print(lapply(s$children,function(x)list(data=x$data,title=x$args$title,mapping=x$mapping,legend=x$args$legend)))
 html<-paste(readLines(paste0(id,'-final-html/index.html'),warn=FALSE),collapse='\n');cat('HTML bytes:',nchar(html),'div count:',length(gregexpr('<div',html,fixed=TRUE)[[1]]),'\n');print(load_inputs(id));cat(attr(load_inputs(id),'limitations'),sep='\n')
}
cat('\nATTEMPTS\n');cat(readLines('attempts.jsonl'),sep='\n')
