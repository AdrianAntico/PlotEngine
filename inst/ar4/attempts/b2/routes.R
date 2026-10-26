source('bootstrap.R')
for(i in c('survey','probability')) {cat('\nROUTE ',i,'\n'); print(vi_discover(intent=i,compact=FALSE,executable=TRUE))}
for(n in c('vi_spec','vi_spec_patch','vi_spec_modify','vi_design','vi_design_register','vi_spec_render')){cat(n,'\n');print(args(get(n)))}
cat(readLines(system.file('HUMAN_AGENT_EXPERIENCE.md',package='VisualizationIntelligence')),sep='\n')
