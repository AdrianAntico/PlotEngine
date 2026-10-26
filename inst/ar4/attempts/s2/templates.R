source('bootstrap.R')
for(id in c('survey','financial','probability')) {cat('\nROUTE',id,'\n');dput(readRDS(paste0(id,'-discovery.rds')))}
print(args(Bars));print(args(Lines));print(args(vi_board))
