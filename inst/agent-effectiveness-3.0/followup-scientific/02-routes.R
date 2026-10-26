source('bootstrap.R')
d <- vi_discover('supplied state vectors and positions', compact=TRUE, executable=TRUE, input_kind='table'); dput(d)
for(n in c('vi_spec','vi_spec_patch','vi_spec_modify','vi_design_register','vi_evolution','vi_export')) {cat(n,'\n'); print(args(get(n)))}
cat(readLines(system.file('HUMAN_AGENT_EXPERIENCE.md',package='VisualizationIntelligence')),sep='\n')
cat(readLines(system.file('examples/human-agent-experience.R',package='VisualizationIntelligence')),sep='\n')
cat(tools::Rd2txt(utils:::.getHelpFile(help('vi_evolution',package='VisualizationIntelligence'))))
