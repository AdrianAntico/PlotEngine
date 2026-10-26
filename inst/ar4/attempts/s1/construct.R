source('bootstrap.R')
for(id in c('ranking','measurement','structural')) {
 inputs<-load_inputs(id); before<-lapply(inputs,copy)
 d<-readRDS(paste0(id,'-discovery.rds')); route<-Filter(function(x)x$id==paste0('experience.',id),d)[[1]]
 spec<-route$constructors[[1]]$minimal_spec
 initial<-attempt(id,'construction',function(){
   saveRDS(spec,paste0(id,'-initial-spec.rds')); print(vi_spec_validate(spec,inputs)); print(vi_spec_inspect(spec))
   obj<-vi_spec_render(spec,inputs,render=FALSE);saveRDS(obj,paste0(id,'-initial-retained.rds'));vi_export(obj,paste0(id,'-initial-html'));obj
 })
 if(!is.null(initial)) {
 final<-attempt(id,'modification',function(){
   children<-spec$children
   if(id=='ranking') {
     children[[1]]<-vi_spec_patch(children[[1]],args=list(title='Ranking: returned point scores and probabilities'),style=list(colors='#007C91',harmony='contrasting'))
     children[[4]]<-vi_spec_patch(children[[4]],args=list(palette=c('#007C91','#B64E16')),style=list(colors='#007C91',harmony='contrasting'))
     children<-children[c(2,1,3,4,5)]
   }
   if(id=='measurement') {
     children[[1]]<-vi_spec_patch(children[[1]],args=list(title='Measurement architecture: reliability is not validity',legend='none'))
     children[[4]]<-vi_spec_patch(children[[4]],args=list(legend='top'))
     children<-children[c(2,1,3,4)]
   }
   if(id=='structural') {
     children[[1]]<-vi_spec_patch(children[[1]],args=list(title='Structural loadings: returned identified fits',palette=c('#007C91','#B64E16')),style=list(mode='dark',style='scientific'))
     children[[2]]<-vi_spec_patch(children[[2]],args=list(title=paste('Returned beta; refused fit:',inputs$refused$code)),style=list(mode='dark',colors='#007C91'))
     removed<-vi_spec_modify(spec,children=children[1]);saveRDS(removed,'structural-removed-spec.rds')
     obj<-vi_spec_render(removed,inputs,render=FALSE);saveRDS(obj,'structural-removed-retained.rds');vi_export(obj,'structural-removed-html')
   }
   out<-vi_spec_modify(spec,children=children)
   saveRDS(out,paste0(id,'-final-spec.rds'));print(vi_spec_validate(out,inputs));print(vi_spec_inspect(out))
   obj<-vi_spec_render(out,inputs,render=FALSE);saveRDS(obj,paste0(id,'-final-retained.rds'));vi_export(obj,paste0(id,'-final-html'));out
 })
 }
 eq<-identical(before,lapply(inputs,copy));record(list(event='input_equality',task=id,equal=eq));stopifnot(eq)
}
