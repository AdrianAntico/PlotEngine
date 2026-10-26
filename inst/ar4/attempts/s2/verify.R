source('bootstrap.R')
for(id in c('survey','financial','probability')) {
 i<-readRDS(paste0(id,'-initial-spec.rds'));f<-readRDS(paste0(id,'-final-spec.rds'))
 cat(id,'initial and final spec validation\n');print(vi_spec_validate(i,load_inputs(id)));print(vi_spec_validate(f,load_inputs(id)))
 cat('RETAINED CHILD STRUCTURE\n');str(readRDS(paste0(id,'-final-retained.rds'))$panels[[1]],max.level=2)
 if(id=='survey')stopifnot(identical(lapply(i$children,`[[`,'mapping'),lapply(f$children,`[[`,'mapping')))
 if(id=='financial')stopifnot(f$args$columns==1L,f$children[[1]]$data=='prices',f$children[[1]]$args$tooltip_digits==2L)
 if(id=='probability')stopifnot(f$children[[2]]$mapping$y=='survival',is.numeric(load_inputs(id)$curves$survival))
}
cat('ALL_SPEC_ASSERTIONS_PASSED\n')
