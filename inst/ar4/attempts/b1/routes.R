source('bootstrap.R')
for(id in c('ranking','measurement','structural')){cat('\nROUTE ',id,'\n');print(vi_discover(intent=paste(id,'package returns'),compact=FALSE,executable=TRUE))}
cat(readLines(system.file('HUMAN_AGENT_EXPERIENCE.md',package='VisualizationIntelligence')),sep='\n')
for(n in c('vi_spec','vi_spec_modify','vi_spec_patch','vi_customize','vi_design_register')){cat('\nARGS ',n,'\n');print(args(get(n)))}
