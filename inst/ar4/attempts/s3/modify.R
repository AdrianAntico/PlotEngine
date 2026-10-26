source('bootstrap.R')
save_output <- function(id,phase,spec,tables,designs=NULL) {
 saveRDS(spec,paste0(id,'-',phase,'-spec.rds')); jsonlite::write_json(spec,paste0(id,'-',phase,'-spec.json'),auto_unbox=TRUE,pretty=TRUE)
 print(vi_spec_inspect(spec)); print(vi_spec_validate(spec,tables,designs=designs))
 obj<-vi_spec_render(spec,tables,designs=designs,render=FALSE); saveRDS(obj,paste0(id,'-',phase,'-retained.rds'))
 receipt<-vi_export(obj,paste0(id,'-',phase,'-html')); saveRDS(receipt,paste0(id,'-',phase,'-receipt.rds')); str(obj,max.level=2); obj
}
registry<-vi_design_register(vi_design_registry(),'review',settings=list(mode='dark',font_size=15,colors='#38bdf8',style='scientific'),kind='project'); saveRDS(registry,'design-registry.rds')
for(id in c('forecast','decision','network')) {
 tables<-load_inputs(id); snapshot<-serialize(tables,NULL); original<-readRDS(paste0(id,'-initial-spec.rds'))
 attempt(id,'modification',function() {
  children<-original$children
  if(id=='forecast') {
   tables$quiet_series<-copy(tables$series[scenario=='quiet']); tables$quiet_sigma<-copy(tables$sigma[scenario=='quiet'])
   lim<-tables$sigma_limits[scenario=='quiet']
   children[[1]]<-vi_spec_modify(vi_spec_patch(children[[1]],args=list(title='Quiet scenario: returned path',tooltip_fields=c('scenario','t','value','regime'))),data='quiet_series')
   children[[2]]<-vi_spec_modify(vi_spec_patch(children[[2]],args=list(title='Quiet scenario: returned sigma (visual padded axis)',y_min=lim$ymin,y_max=lim$ymax)),data='quiet_sigma')
   children[[3]]<-vi_spec_modify(vi_spec_patch(children[[1]],args=list(title='Quiet: exact supplied time navigation',show_symbol=TRUE)),frames=list(data_ref='quiet_series',time='t',keys='scenario',index=1L))
   children[[4]]<-vi_spec('vi_line',data='quiet_series',mapping=list(x='t',y='regime'),args=list(title='Quiet: returned regime labels',x_label='Supplied time',y_label='Returned regime',show_symbol=TRUE),native=list(animation=FALSE))
  }
  if(id=='decision') for(i in seq_along(children)) children[[i]]<-vi_spec_patch(children[[i]],args=list(title=c('Returned resource frontier: no inferred optimum','Returned marginal outcome per supplied resource','Supplied requested choices: availability only as returned')[i],x_label='Supplied resource',y_label=c('Returned outcome','Returned marginal outcome','Returned outcome')[i]))
  if(id=='network') {
   for(i in seq_along(children)) children[[i]]<-vi_spec_patch(children[[i]],args=list(title=paste('Network evidence:',c('returned state counts','returned reach','returned betweenness')[i])))
   children[[4]]<-readRDS('network-discovery.rds')[[1]]$constructors[[3]]$minimal_spec
   children[[4]]<-vi_spec_patch(children[[4]],args=list(title='Supplied relationships: persistent node IDs'))
   children[[5]]<-vi_spec_modify(vi_spec_patch(children[[1]],args=list(title='Exact supplied network count states',show_symbol=TRUE)),frames=list(data_ref='counts',time='time',keys='state',scenario='scenario',index=1L))
  }
  final<-vi_spec_modify(original,children=children,design='review'); save_output(id,'final',final,tables,registry)
 })
 base<-load_inputs(id)
 checks<-lapply(names(base),function(n) list(table=n,columns_identical=identical(lapply(tables[[n]],identity),lapply(base[[n]],identity)),all_equal=all.equal(tables[[n]],base[[n]])))
 print(checks); jsonlite::write_json(checks,paste0(id,'-equality.json'),pretty=TRUE,auto_unbox=TRUE)
 saveRDS(tables,paste0(id,'-final-inputs.rds'))
}
