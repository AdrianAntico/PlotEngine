source('bootstrap.R')
print(vi_discover())
for(id in c('mathematical','inquiry','geometry')) {cat('\nINPUT',id,'\n'); str(load_inputs(id),max.level=2);cat(readLines(paste0('../inputs-successor/',id,'-manifest.json')),sep='\n')}
for(n in c('vi_spec','vi_spec_render','vi_spec_modify','vi_spec_inspect','vi_design_register','vi_evolution')){cat('\nHELP',n,'\n');cat(tools::Rd2txt(utils:::.getHelpFile(help(n,package='VisualizationIntelligence'))))}
