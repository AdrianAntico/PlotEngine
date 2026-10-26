source('bootstrap.R')
save_output <- function(id,phase,spec,tables,designs=NULL) {
 saveRDS(spec,paste0(id,'-',phase,'-spec.rds'))
 jsonlite::write_json(spec,paste0(id,'-',phase,'-spec.json'),auto_unbox=TRUE,pretty=TRUE)
 print(vi_spec_inspect(spec)); print(vi_spec_validate(spec,tables,designs=designs))
 obj<-vi_spec_render(spec,tables,designs=designs,render=FALSE)
 saveRDS(obj,paste0(id,'-',phase,'-retained.rds'))
 print(vi_export(obj,paste0(id,'-',phase,'-html')))
 cat('RETAINED',id,phase,class(obj),'\n'); str(obj,max.level=1)
 obj
}
for(id in c('forecast','decision','network')) {
 tables<-load_inputs(id); before<-lapply(tables,copy)
 spec<-readRDS(paste0(id,'-discovery.rds'))[[1]]$constructors[[1]]$minimal_spec
 attempt(id,'construction',function() save_output(id,'initial',spec,tables))
 cat('EQUALITY',id,all(mapply(identical,before,tables)),'\n')
 saveRDS(list(equal=all(mapply(identical,before,tables))),paste0(id,'-initial-equality.rds'))
}
