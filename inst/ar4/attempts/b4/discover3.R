source('bootstrap.R')
for(i in c('experience.mathematical','experience.inquiry','3D scatter')) {cat('\nROUTE',i,'\n');d<-vi_discover(i);for(r in d) {cat(r$id,'\n');for(c in r$constructors) {cat(c$name,'\n');print(c$minimal_spec)}}}
for(n in c('vi_scatter3d','vi_scatter','vi_board','vi_prepare_frames','vi_frame','vi_design','vi_spec_patch')) {cat('\nARGS',n,'\n');if(exists(n))print(args(get(n)))}
print(grep('frame|seek',getNamespaceExports('VisualizationIntelligence'),value=TRUE))
