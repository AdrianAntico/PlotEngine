source('bootstrap.R')
dput(vi_discover('scatter',compact=TRUE,executable=TRUE,input_kind='table',limit=1))
print(args(vi_prepare_frames)); print(args(vi_frame_index)); print(args(vi_scatter))
cat(readLines(system.file('examples/phase-explorer.R',package='VisualizationIntelligence')),sep='\n')
