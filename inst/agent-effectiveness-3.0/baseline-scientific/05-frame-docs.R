source('bootstrap.R')
cat(readLines(system.file('examples/phase-explorer.R',package='PlotEngine')),sep='\n')
cat(readLines(system.file('schema/visualization-spec-1.0.json',package='PlotEngine')),sep='\n')
print(args(vi_vector_field));h<-help('vi_vector_field',package='PlotEngine');cat(tools::Rd2txt(utils:::.getHelpFile(h)))
