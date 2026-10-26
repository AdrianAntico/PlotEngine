source('bootstrap.R')
for(id in c('ranking','measurement','structural')) {
 d<-vi_discover(intent=paste0('experience.',id),compact=FALSE,executable=TRUE)
 route<-Filter(function(x) identical(x$id,paste0('experience.',id)),d)[[1]]
 s<-route$constructors[[1]]$minimal_spec
 saveRDS(s,paste0(id,'-initial-spec.rds')); dput(s,file=paste0(id,'-initial-spec.R'))
 inputs<-load_inputs(id); before<-copy(inputs)
 result<-attempt(id,'construction',function(){print(vi_spec_inspect(s));print(vi_spec_validate(s,data=inputs));chart<-vi_spec_render(s,data=inputs,render=FALSE);saveRDS(chart,paste0(id,'-initial-retained.rds'));print(vi_export(chart,paste0(id,'-initial-html')));chart})
 saveRDS(result,paste0(id,'-construction-result.rds'))
 cat(id,'input equality:',identical(before,inputs),'\n');stopifnot(identical(before,inputs))
}
