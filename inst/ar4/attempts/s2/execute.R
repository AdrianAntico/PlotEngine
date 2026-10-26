source('bootstrap.R')
save_spec<-function(s,p){saveRDS(s,paste0(p,'-spec.rds'));jsonlite::write_json(s,paste0(p,'-spec.json'),auto_unbox=TRUE,pretty=TRUE);print(vi_spec_inspect(s))}
save_chart<-function(s,d,p){print(vi_spec_validate(s,d));r<-vi_spec_render(s,d,render=FALSE);saveRDS(r,paste0(p,'-retained.rds'));print(vi_export(r,p));cat('RETAINED',p,'\n');str(r,max.level=2);r}
for(id in c('survey','financial','probability')) {
 d<-load_inputs(id);before<-data.table::copy(d)
 routes<-readRDS(paste0(id,'-discovery.rds'));route<-routes[[which(vapply(routes,function(x)x$id,character(1))==paste0('experience.',id))]]
 initial<-attempt(id,'construction',function(){t<-route$constructors[[1]]$minimal_spec;s<-vi_spec(t$family,children=t$children,args=t$args);save_spec(s,paste0(id,'-initial'));save_chart(s,d,paste0(id,'-initial'));s})
 if(!is.null(initial)) final<-attempt(id,'modification',function(){
  ch<-initial$children
  if(id=='survey') {ch[[1]]<-vi_spec_patch(ch[[1]],args=list(title='Survey totals by weighting assumption',x_label='Returned estimator label',y_label='Returned population total'));ch[[2]]<-vi_spec_patch(ch[[2]],args=list(title='Supplied uncertainty: standard errors',x_label='Returned estimator label',y_label='Returned standard error (not an interval)'));s<-vi_spec_modify(initial,children=ch);s<-vi_spec_patch(s,style=list(mode='dark',style='scientific',contrast='high',font_size=14))}
  if(id=='financial') {ch[[3]]<-vi_spec_patch(ch[[3]],args=list(title='Returned claim values: call, put and forward',tooltip_digits=2L));ch[[4]]<-vi_spec_patch(ch[[4]],args=list(tooltip_digits=3L));s<-vi_spec_modify(initial,children=ch[c(3,1,2,4,5)]);s<-vi_spec_patch(s,args=list(columns=1L))}
  if(id=='probability') {ch[[2]]<-vi_spec_patch(ch[[2]],mapping=list(y='survival'),args=list(title='Supplied survival ordinates on the distribution grid',y_label='Survival probability'));s<-vi_spec_modify(initial,children=ch);s<-vi_spec_patch(s,style=list(mode='dark',style='scientific',contrast='high',font_size=14))}
  save_spec(s,paste0(id,'-final'));save_chart(s,d,paste0(id,'-final'));s
 })
 equality<-isTRUE(all.equal(before,d));cat('INPUT_EQUAL',id,equality,'\n');record(list(event='input_equality',task=id,equal=equality));stopifnot(equality)
}
