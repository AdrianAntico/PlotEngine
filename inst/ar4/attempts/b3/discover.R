source('bootstrap.R')
print(vi_discover())
for(n in c('vi_spec','vi_spec_render','vi_spec_modify','vi_spec_inspect','vi_export','vi_save')) {cat('\nHELP',n,'\n'); print(args(get(n))); h<-help(n,package='VisualizationIntelligence'); if(length(h)) cat(tools::Rd2txt(utils:::.getHelpFile(h)))}
for(id in c('forecast','decision','network')) {cat('\nINPUT',id,'\n'); print(jsonlite::fromJSON(paste0('../inputs/',id,'-manifest.json')));str(load_inputs(id),max.level=2)}
