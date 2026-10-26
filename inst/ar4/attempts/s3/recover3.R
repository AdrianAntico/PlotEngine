source('bootstrap.R')
tables<-readRDS('network-final-inputs.rds'); spec<-readRDS('network-recovery-spec.rds'); registry<-readRDS('design-registry.rds')
attempt('network','recovery',function() {
 final<-vi_spec_modify(spec,children=spec$children[1:4]); saveRDS(final,'network-supported-final-spec.rds'); jsonlite::write_json(final,'network-supported-final-spec.json',pretty=TRUE,auto_unbox=TRUE)
 print(vi_spec_inspect(final)); print(vi_spec_validate(final,tables,designs=registry)); obj<-vi_spec_render(final,tables,designs=registry,render=FALSE); saveRDS(obj,'network-supported-final-retained.rds'); vi_export(obj,'network-supported-final-html'); str(obj,max.level=2)
})
# Check copied/read-back values rather than data.table external-pointer identity.
for(id in c('forecast','decision','network')) {
 original<-load_inputs(id); final<-readRDS(paste0(id,'-final-inputs.rds'))
 checks<-vapply(names(original),function(n) identical(as.list(original[[n]]),as.list(final[[n]])),logical(1))
 print(checks); stopifnot(all(checks)); jsonlite::write_json(as.list(checks),paste0(id,'-value-equality.json'),auto_unbox=TRUE,pretty=TRUE)
}
