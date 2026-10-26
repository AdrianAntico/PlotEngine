source('bootstrap.R')
d<-vi_discover('scatter3D',compact=FALSE,executable=TRUE);for(x in d){cat(x$id,'\n');for(z in x$constructors)dput(z$minimal_spec)}
d<-readRDS('inquiry-discovery.rds');dput(d[[1]]$constructors[[3]]$minimal_spec)
for(n in c('vi_frame_index','vi_frame_data','vi_board','vi_scatter3d','vi_scatter3D')){cat(n,'\n');if(exists(n))print(args(get(n)))}
cat(tools::Rd2txt(utils:::.getHelpFile(help('vi_frame_data',package='VisualizationIntelligence'))))
