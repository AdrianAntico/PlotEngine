source('bootstrap.R')
for(i in c('mathematical','inquiry','supplied 3D points','supplied state vectors and positions')) {cat('\nDISCOVER',i,'\n');str(vi_discover(i),max.level=7)}
cat(readLines(system.file('HUMAN_AGENT_EXPERIENCE.md',package='VisualizationIntelligence')),sep='\n')
