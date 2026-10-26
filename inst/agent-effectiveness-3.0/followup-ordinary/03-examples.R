source('bootstrap.R')
cat(readLines(system.file('HUMAN_AGENT_EXPERIENCE.md',package='VisualizationIntelligence')),sep='\n')
cat(readLines(system.file('examples/human-agent-experience.R',package='VisualizationIntelligence')),sep='\n')
for(n in c('vi_spec','vi_spec_modify','vi_spec_patch','vi_design','vi_design_register','vi_spec_render','vi_spec_inspect','vi_design_registry','vi_spec_json')) {cat('\nARGS ',n,'\n');print(args(get(n)))}
print(vi_discover('compare quarterly amounts',roles=c('x','y'),input_kind='table',executable=TRUE,compact=TRUE))
print(vi_discover('automatic fitted forecast estimation',include_unavailable=TRUE))