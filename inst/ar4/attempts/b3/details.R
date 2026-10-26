source('bootstrap.R')
for(id in c('forecast','decision','network')) {cat('\nROUTE',id,'\n'); d<-vi_discover(intent=paste('experience',id),compact=FALSE,executable=TRUE); str(unclass(d),max.level=6)}
for(n in c('vi_evolution','vi_spec_patch','vi_design_register','vi_design','vi_frame_data','vi_frame_chart')) {cat('\nHELP',n,'\n'); print(args(get(n)));h<-help(n,package='VisualizationIntelligence');if(length(h))cat(tools::Rd2txt(utils:::.getHelpFile(h)))}
