source('bootstrap.R')
for(id in c('mathematical','inquiry')){d<-readRDS(paste0(id,'-discovery.rds'));for(x in d)if(grepl('experience',x$id))dput(x)}
dput(unclass(vi_discover('supplied state vectors and positions',compact=FALSE,executable=TRUE)))
cat(readLines(system.file('HUMAN_AGENT_EXPERIENCE.md',package='PlotEngine')),sep='\n')
cat('\nFRAME EXPORTS\n');print(grep('frame|state|seek',getNamespaceExports('PlotEngine'),value=TRUE))
