source('bootstrap.R')
for(id in c('ranking','measurement','structural')) {cat('\nROUTE',id,'\n');dput(unclass(readRDS(paste0(id,'-discovery.rds'))))}
print(args(vi_spec_modify));print(args(vi_spec_patch))
