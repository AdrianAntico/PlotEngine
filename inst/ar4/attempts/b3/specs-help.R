source('bootstrap.R')
for(id in c('forecast','decision','network')) {d<-vi_discover(intent=paste('experience',id),executable=TRUE)[[1]]; cat('\n',id,'\n');dput(d$constructors[[1]]$minimal_spec);print(d$time_scenario);print(d$limits)}
p<-system.file('HUMAN_AGENT_EXPERIENCE.md',package='VisualizationIntelligence');cat(readLines(p),sep='\n')
