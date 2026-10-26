source('bootstrap.R')
d<-load_inputs('mathematical');baseline<-lapply(d,function(t)lapply(t,identity))
attempt('mathematical','recovery',function(){s<-readRDS('mathematical-final-spec.rds');o<-vi_spec_render(s,d,designs=readRDS('designs.rds'),render=FALSE);saveRDS(o,'mathematical-verified-retained.rds');saveRDS(d,'mathematical-render-inputs.rds');eq<-identical(lapply(d,function(t)lapply(t,identity)),baseline);stopifnot(eq);writeLines('true','mathematical-value-equality.json');eq})
