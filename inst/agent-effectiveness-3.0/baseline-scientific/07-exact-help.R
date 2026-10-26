source('bootstrap.R')
for(n in c('vi_frame_index','vi_prepare_frames','vi_frame_data')) {print(args(get(n)));h<-help(n,package='VisualizationIntelligence');cat(tools::Rd2txt(utils:::.getHelpFile(h)))}
