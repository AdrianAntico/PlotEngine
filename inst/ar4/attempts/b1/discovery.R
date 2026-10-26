source('bootstrap.R')
print(vi_discover())
for (n in c('vi_spec','vi_spec_render','vi_spec_modify','vi_spec_patch','vi_spec_inspect','vi_export','vi_save')) {cat('\nHELP ',n,'\n');print(utils:::.getHelpFile(help(n,package='VisualizationIntelligence')))}
for(id in c('ranking','measurement','structural')){cat('\nINPUT ',id,'\n');str(load_inputs(id));cat(readLines(paste0('../inputs/',id,'-manifest.json')),sep='\n')}
