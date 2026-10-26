source('bootstrap.R')
d<-vi_discover('3D scatter');print(d[[1]])
for(n in c('vi_points_3d','vi_frame_index','vi_frame_data','vi_frame_chart')) {if(exists(n)){print(args(get(n)));h<-help(n,package='VisualizationIntelligence');if(length(h))cat(tools::Rd2txt(utils:::.getHelpFile(h)))}}
