source('bootstrap.R')
for(id in c('forecast','decision','network')) {cat('\nROUTE',id,'\n'); dput(readRDS(paste0(id,'-discovery.rds')))}
print(args(vi_spec_patch));print(args(vi_spec_modify)); print(args(vi_spec))
