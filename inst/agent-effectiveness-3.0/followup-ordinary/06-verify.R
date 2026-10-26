source('bootstrap.R')
v <- readRDS('verification.rds')
compatible <- vi_discover('bar',roles=c('x','y'),interactions=c('multi_view','identity_selection'),input_kind='table',executable=TRUE,compact=TRUE)
print(compatible)
tryCatch({ request <- vi_spec('analytical.plot_forecast','ordinary',mapping=list(x='id',y='actual')); vi_spec_render(request,inputs) },error=function(e) cat('UNSUPPORTED FORECAST REQUEST: ',conditionMessage(e),'\n'))
cat('RECOVERY: retain supplied adjusted amounts and rates; supplied planned layer was shown only as planned. No fit, extrapolation, or estimated uncertainty was generated.\n')
for (n in c('initial','planned-added','final')) {
 s <- readRDS(paste0(n,'-spec.rds'))
 print(vi_spec_validate(s,data=inputs,designs=v$registry))
 cat(n, 'export bytes',file.info(file.path(n,'index.html'))$size,'\n')
}
print(vi_spec_inspect(v$final,data=inputs,designs=v$registry))
cat('INPUTS_IDENTICAL=',identical(inputs,original_inputs),'\n');stopifnot(identical(inputs,original_inputs))