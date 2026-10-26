source('bootstrap.R')
tables<-readRDS('network-final-inputs.rds'); spec<-readRDS('network-final-spec.rds'); registry<-readRDS('design-registry.rds')
attempt('network','recovery',function() {
 children<-spec$children
 for(i in c(1,2,3,5)) children[[i]]<-vi_spec_modify(children[[i]],design='review')
 children[[4]]<-vi_spec_patch(children[[4]],args=list(style=list(route='orthogonal',background='#111827',label_color='#f8fafc')))
 final<-vi_spec_modify(spec,design=NULL,children=children)
 saveRDS(final,'network-recovery-spec.rds'); jsonlite::write_json(final,'network-recovery-spec.json',auto_unbox=TRUE,pretty=TRUE)
 print(vi_spec_validate(final,tables,designs=registry)); print(vi_spec_inspect(final))
 obj<-vi_spec_render(final,tables,designs=registry,render=FALSE); saveRDS(obj,'network-recovery-retained.rds'); print(vi_export(obj,'network-recovery-html')); str(obj,max.level=2)
})
for(id in c('forecast','decision','network')) {cat(id,'\n'); print(jsonlite::read_json(paste0(id,'-equality.json')))}
