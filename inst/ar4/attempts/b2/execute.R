source('bootstrap.R')
record(list(task='financial',status='blocked_not_executed',reason='Input manifest unavailable_or_failed: mc$summary$se must be finite returned numbers.'))
for(id in c('survey','probability')) {
 inputs<-load_inputs(id); before<-serialize(inputs,NULL)
 routes<-readRDS(paste0(id,'-discovery.rds')); route<-Filter(function(r)r$id==paste0('experience.',id),routes)[[1]]
 initial<-route$constructors[[1]]$minimal_spec
 saveRDS(initial,paste0(id,'-initial-spec.rds')); jsonlite::write_json(initial,paste0(id,'-initial-spec.json'),auto_unbox=TRUE,pretty=TRUE)
 result<-attempt(id,'construction',function(){print(vi_spec_inspect(initial));print(vi_spec_validate(initial,inputs));chart<-vi_spec_render(initial,inputs,render=FALSE);saveRDS(chart,paste0(id,'-initial-retained.rds'));print(vi_export(chart,paste0(id,'-initial-html')));chart})
 if(!is.null(result)) {
 final<-attempt(id,'modification',function(){
 children<-initial$children
 if(id=='survey') {
 children[[1]]<-vi_spec_patch(children[[1]],args=list(title='Survey totals by weighting assumption',x_label='Returned estimator label',y_label='Returned population total'),style=list(mode='dark',style='scientific',contrast='high'))
 children[[2]]<-vi_spec_patch(children[[2]],args=list(title='Supplied uncertainty by weighting assumption',x_label='Returned estimator label',y_label='Returned standard error'),style=list(mode='dark',style='scientific',contrast='high'))
 } else {
 children<-lapply(children,function(s)vi_spec_patch(s,style=list(mode='dark',style='scientific',contrast='high')))
 children[[1]]<-vi_spec_patch(children[[1]],mapping=list(y='survival'),args=list(title='Returned survival on the supplied x grid',y_label='Survival probability'))
 }
 spec<-vi_spec_modify(initial,children=children)
 saveRDS(spec,paste0(id,'-final-spec.rds'));jsonlite::write_json(spec,paste0(id,'-final-spec.json'),auto_unbox=TRUE,pretty=TRUE)
 print(vi_spec_inspect(spec));print(vi_spec_validate(spec,inputs));chart<-vi_spec_render(spec,inputs,render=FALSE);saveRDS(chart,paste0(id,'-final-retained.rds'));print(vi_export(chart,paste0(id,'-final-html')));spec
 })
 }
 record(list(task=id,event='input_equality',identical=identical(before,serialize(inputs,NULL)),reload_equal=isTRUE(all.equal(inputs,load_inputs(id)))))
}
