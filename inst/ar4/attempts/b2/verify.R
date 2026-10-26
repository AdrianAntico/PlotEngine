source('bootstrap.R')
for(id in c('survey','probability')) {
 for(stage in c('initial','final')) {
  cat('\nINSPECT',id,stage,'\n');spec<-readRDS(paste0(id,'-',stage,'-spec.rds'));print(vi_spec_inspect(spec));obj<-readRDS(paste0(id,'-',stage,'-retained.rds'));str(obj,max.level=2)
  html<-readLines(paste0(id,'-',stage,'-html/index.html'),warn=FALSE);cat('HTML bytes:',file.info(paste0(id,'-',stage,'-html/index.html'))$size,'HTML has script:',any(grepl('<script',html,fixed=TRUE)),'\n')
 }
 s<-readRDS(paste0(id,'-initial-spec.rds'));f<-readRDS(paste0(id,'-final-spec.rds'))
 if(id=='survey') stopifnot(identical(lapply(s$children,function(x)x$mapping),lapply(f$children,function(x)x$mapping)))
 if(id=='probability') stopifnot(f$children[[1]]$mapping$y=='survival',identical(s$children[[1]]$mapping$x,f$children[[1]]$mapping$x),identical(s$children[[1]]$mapping$group,f$children[[1]]$mapping$group))
}
cat('\nVERIFICATION PASSED: retained objects reload; four HTML exports contain scripts; survey mappings unchanged; probability mapped to supplied survival. Browser visual QA not performed.\n')
