source('bootstrap.R')
cat(readLines(system.file('AGENT_USABILITY.md',package='VisualizationIntelligence')),sep='\n')
d<-vi_discover('bar',compact=TRUE);str(d)
f<-vi_discover('automatic fitted forecast estimation',include_unavailable=TRUE,compact=TRUE);str(f)
