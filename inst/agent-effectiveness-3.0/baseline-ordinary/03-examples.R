source('bootstrap.R')
cat(readLines(system.file('HUMAN_AGENT_EXPERIENCE.md',package='VisualizationIntelligence')),sep='\n')
cat(readLines(system.file('examples/human-agent-experience.R',package='VisualizationIntelligence')),sep='\n')
print(vi_discover('compare quarterly actual planned amounts',roles=c('x','y'),executable=TRUE,input_kind='table',compact=TRUE))
print(vi_discover('automatic fitted forecast estimation',include_unavailable=TRUE,compact=TRUE))
for(n in c('vi_spec','vi_spec_modify','vi_spec_inspect','vi_design_register','vi_design','vi_spec_render','vi_spec_patch')) {cat('\nARGS',n,'\n');print(args(get(n)))}
