source('bootstrap.R')
x<-load_inputs('ranking');b<-copy(x);cat('Before render identical copy:',identical(b,x),'\n');print(all.equal(b,x));print(lapply(x,attributes));print(args(vi_board))
for(id in c('measurement','structural')) {
 d<-vi_discover(intent=paste0('experience.',id),compact=FALSE,executable=TRUE);route<-Filter(function(x) identical(x$id,paste0('experience.',id)),d)[[1]];s<-route$constructors[[1]]$minimal_spec
 saveRDS(s,paste0(id,'-initial-spec.rds'));dput(s,file=paste0(id,'-initial-spec.R'));inputs<-load_inputs(id);before<-lapply(inputs,as.data.frame)
 result<-attempt(id,'construction',function(){print(vi_spec_inspect(s));print(vi_spec_validate(s,data=inputs));chart<-vi_spec_render(s,data=inputs,render=FALSE);saveRDS(chart,paste0(id,'-initial-retained.rds'));vi_export(chart,paste0(id,'-initial-html'));chart})
 saveRDS(result,paste0(id,'-construction-result.rds'));cat(id,'values equality:',identical(before,lapply(inputs,as.data.frame)),'\n')
}
