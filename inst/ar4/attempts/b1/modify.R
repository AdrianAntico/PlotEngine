source('bootstrap.R')
for(id in c('ranking','measurement','structural')) {
 inputs<-load_inputs(id);before<-lapply(inputs,as.data.frame);s<-readRDS(paste0(id,'-initial-spec.rds'))
 result<-attempt(id,'modification',function(){
  ch<-s$children
  if(id=='ranking') {
   ch[[1]]<-vi_spec_patch(ch[[1]],args=list(title='Ranking probabilities and supplied uncertainty'))
   ch[[4]]<-vi_spec_patch(ch[[4]],args=list(palette=c('#007F73','#B45F06')))
   ch<-ch[c(3,2,1,4,5)]
   s<-vi_spec_modify(s,children=ch)
   s<-vi_spec_patch(s,style=list(colors=c('#007F73','#B45F06'),harmony='preferred',style='scientific'))
  }
  if(id=='measurement') {
   ch[[1]]<-vi_spec_patch(ch[[1]],args=list(title='Measurement architecture and returned reliability'))
   ch<-lapply(ch,function(z) vi_spec_patch(z,args=list(legend='top')))
   s<-vi_spec_modify(s,children=ch[c(2,1,3,4)])
  }
  if(id=='structural') {
   ch[[1]]<-vi_spec_patch(ch[[1]],args=list(title='Structural decomposition: returned loadings',palette=c('#007F73','#B45F06')))
   ch[[2]]<-vi_spec_patch(ch[[2]],args=list(title='Accepted beta only; WEAKLY_IDENTIFIED fit refused'))
   s<-vi_spec_modify(s,children=ch)
   s<-vi_spec_patch(s,style=list(mode='light',colors=c('#007F73','#B45F06'),harmony='preferred',style='scientific'))
   removed<-vi_spec_modify(s,children=ch[1]);saveRDS(removed,'structural-removed-spec.rds');rc<-vi_spec_render(removed,data=inputs,render=FALSE);saveRDS(rc,'structural-removed-retained.rds');vi_export(rc,'structural-removed-html')
   s<-vi_spec_modify(removed,children=ch)
  }
  saveRDS(s,paste0(id,'-final-spec.rds'));dput(s,file=paste0(id,'-final-spec.R'));print(vi_spec_inspect(s));print(vi_spec_validate(s,data=inputs))
  chart<-vi_spec_render(s,data=inputs,render=FALSE);saveRDS(chart,paste0(id,'-final-retained.rds'));vi_export(chart,paste0(id,'-final-html'),title=paste(id,'returned evidence'));chart
 })
 cat(id,'unchanged values:',identical(before,lapply(inputs,as.data.frame)),'\n');stopifnot(identical(before,lapply(inputs,as.data.frame)))
 saveRDS(list(values_equal=identical(before,lapply(inputs,as.data.frame)),tables=before),paste0(id,'-input-equality.rds'))
}
