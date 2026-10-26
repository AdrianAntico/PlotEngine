source('bootstrap.R')
d<-readRDS('supplied-3D-positions-discovery.rds');dput(d[[1]]$constructors)
print(grep('3D|3d|Points|position',getNamespaceExports('VisualizationIntelligence'),value=TRUE))
