source('bootstrap.R')
for(id in c('forecast','decision','network')) {cat('\nROUTE',id,'\n'); print(vi_discover(intent=paste('experience',id),compact=FALSE,executable=TRUE))}
cat('\nEXPORTED\n'); print(grep('experience|frame|evolution|design',getNamespaceExports('VisualizationIntelligence'),value=TRUE))
