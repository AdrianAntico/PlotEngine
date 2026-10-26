source('bootstrap.R')
cat('REQUEST: automatic fitted forecast estimation\n')
f <- vi_discover('automatic fitted forecast estimation',include_unavailable=TRUE,compact=TRUE)
forecast <- Filter(function(x) x$id=='analytical.plot_forecast',f)[[1]]
print(forecast)
tryCatch({s <- vi_spec('analytical.plot_forecast',data='ordinary',mapping=list(x='id',y='actual')); vi_spec_render(s,data=inputs)},error=function(e) cat('FORECAST REQUEST REFUSED:',conditionMessage(e),'\n'))
x <- readRDS('readback.rds')
print(vi_spec_inspect(x$initial)); print(vi_spec_inspect(x$final))
stopifnot(identical(inputs,original_inputs)); print(all.equal(inputs,x$inputs))
for(p in c('initial-view','planned-stage','final-view')) {
 m <- jsonlite::fromJSON(file.path(p,'manifest.json'),simplifyVector=FALSE)
 for(f in m$files) stopifnot(file.exists(file.path(p,f$path)),identical(digest::digest(file=file.path(p,f$path),algo='sha256'),f$sha256))
 html <- paste(readLines(file.path(p,'index.html'),warn=FALSE),collapse='\n')
 cat(p,'HTML bytes:',nchar(html,type='bytes'),'manifest verified\n')
}
cat('Recovery: render supplied actual/adjusted/planned/rate values only. No fitting or inferred forecast.\nINPUTS IDENTICAL:',identical(inputs,original_inputs),'\n')

