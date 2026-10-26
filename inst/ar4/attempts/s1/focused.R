source('bootstrap.R')
for(id in c('measurement','structural')) {d<-readRDS(paste0(id,'-discovery.rds'));r<-Filter(function(x)x$id==paste0('experience.',id),d)[[1]];cat(id,'\n');dput(r$constructors[[1]]$minimal_spec)}
cat(readLines(system.file('HUMAN_AGENT_EXPERIENCE.md',package='VisualizationIntelligence')),sep='\n')
