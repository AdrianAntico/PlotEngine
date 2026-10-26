source('bootstrap.R')
print(vi_discover())
print(args(vi_spec)); print(args(vi_spec_render))
for(id in c('ranking','measurement','structural')) {cat('\nMANIFEST',id,'\n');cat(readLines(paste0('../inputs-successor/',id,'-manifest.json')),sep='\n');str(load_inputs(id),max.level=2)}
