source('bootstrap.R')
for(id in c('forecast','decision','network')) {cat('\nROUTE',id,'\n'); d<-vi_discover(intent=paste(id,'package returns'),compact=TRUE,executable=TRUE,data_refs=names(load_inputs(id))); print(d); saveRDS(d,paste0(id,'-discovery.rds'))}
cat(readLines(system.file('HUMAN_AGENT_EXPERIENCE.md',package='VisualizationIntelligence')),sep='\n')
