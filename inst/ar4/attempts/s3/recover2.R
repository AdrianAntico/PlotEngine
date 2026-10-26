source('bootstrap.R')
tables<-readRDS('network-final-inputs.rds'); spec<-readRDS('network-recovery-spec.rds'); registry<-readRDS('design-registry.rds')
attempt('network','recovery',function() {
 scene<-spec$children[[4]]; saveRDS(scene,'network-scene-spec.rds'); obj<-vi_spec_render(scene,tables,render=FALSE); saveRDS(obj,'network-scene-retained.rds'); vi_export(obj,'network-scene-html')
})
attempt('network','recovery',function() {
 final<-vi_spec_modify(spec,children=spec$children[c(1,2,3,5)])
 saveRDS(final,'network-eventual-spec.rds'); jsonlite::write_json(final,'network-eventual-spec.json',auto_unbox=TRUE,pretty=TRUE)
 print(vi_spec_inspect(final)); print(vi_spec_validate(final,tables,designs=registry)); obj<-vi_spec_render(final,tables,designs=registry,render=FALSE); saveRDS(obj,'network-eventual-retained.rds'); vi_export(obj,'network-eventual-html'); str(obj,max.level=2)
})
for(id in c('forecast','decision','network')) {
 x<-load_inputs(id); y<-load_inputs(id); print(list(task=id,identical_loaded=identical(x,y),equal_loaded=all.equal(x,y))); print(lapply(x,head))
}
