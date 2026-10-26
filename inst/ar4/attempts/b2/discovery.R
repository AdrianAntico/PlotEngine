source('bootstrap.R')
print(vi_discover())
for(n in c('vi_spec','vi_spec_render','vi_spec_modify','vi_spec_inspect','vi_export','vi_design')) {cat('\nHELP ',n,'\n'); print(utils:::.getHelpFile(help(n,package='VisualizationIntelligence')))}
for(id in c('survey','financial','probability')) {cat('\nMANIFEST ',id,'\n'); cat(readLines(paste0('../inputs/',id,'-manifest.json')),sep='\n'); if(id!='financial'){x<-load_inputs(id);str(x)}}
