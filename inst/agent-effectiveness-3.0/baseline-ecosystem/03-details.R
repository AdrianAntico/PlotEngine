source('bootstrap.R')
x<-vi_discover('ranking uncertainty stability',limit=5)
str(x,max.level=5)
cat(readLines(system.file('HUMAN_AGENT_EXPERIENCE.md',package='VisualizationIntelligence')),sep='\n')
cat('\nEXAMPLES\n');cat(readLines(system.file('examples/human-agent-experience.R',package='VisualizationIntelligence')),sep='\n')
for(n in c('vi_spec','vi_spec_modify','vi_spec_inspect','vi_design','vi_design_registry','vi_design_register','vi_spec_render')){cat('\n',n,'\n');print(args(get(n)))}
