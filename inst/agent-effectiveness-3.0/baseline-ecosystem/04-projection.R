source('bootstrap.R')
d<-vi_discover('ranking uncertainty stability')[[1]]
cat(jsonlite::toJSON(d$constructors[[1]]$minimal_spec,auto_unbox=TRUE,pretty=TRUE))
cat('\nEXAMPLE\n');cat(readLines(system.file('examples/ecosystem-agent.R',package='VisualizationIntelligence')),sep='\n')
tables<-vi_experience_tables('experience.ranking',inputs$ranking);print(tables);str(tables)
