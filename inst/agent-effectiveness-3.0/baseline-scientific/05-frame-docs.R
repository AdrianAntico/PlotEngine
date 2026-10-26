source('bootstrap.R')
cat(readLines(system.file('examples/phase-explorer.R',package='VisualizationIntelligence')),sep='\n')
cat(readLines(system.file('schema/visualization-spec-1.0.json',package='VisualizationIntelligence')),sep='\n')
print(args(vi_vector_field));h<-help('vi_vector_field',package='VisualizationIntelligence');cat(tools::Rd2txt(utils:::.getHelpFile(h)))
