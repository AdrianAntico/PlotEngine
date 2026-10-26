source('bootstrap.R')
for(id in c('ranking','measurement','structural')) {
 cat('\nEXPERIENCE',id,'\n');inp<-load_inputs(id);for(n in names(inp)) {cat(n,'\n');print(inp[[n]])}
 for(stage in c('initial','final')) {s<-readRDS(paste0(id,'-',stage,'-spec.rds'));o<-readRDS(paste0(id,'-',stage,'-retained.rds'));cat(stage,'spec\n');dput(s);cat('retained structure\n');str(o,max.level=3);p<-paste0(id,'-',stage,'-html/index.html');cat('HTML bytes:',file.info(p)$size,'\n');stopifnot(file.info(p)$size>0)}
}
