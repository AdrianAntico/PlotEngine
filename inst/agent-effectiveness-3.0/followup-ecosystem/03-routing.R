source('bootstrap.R')
d <- vi_discover('ranking package returns',compact=TRUE,executable=TRUE)
dput(d)
cat(readLines(system.file('examples/ecosystem-agent.R',package='VisualizationIntelligence')),sep='\n')
cat('\nPROJECTION HELP\n'); print(tools::Rd2txt(utils:::.getHelpFile(help('vi_experience_tables',package='VisualizationIntelligence'))))
for(n in c('vi_spec','vi_spec_patch','vi_spec_modify','vi_spec_inspect','vi_experience_tables','vi_board')) {cat(n,'\n');print(args(get(n)))}
