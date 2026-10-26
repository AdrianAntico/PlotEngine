source('bootstrap.R')
print(vi_discover())
for (n in c('vi_spec','vi_spec_render','vi_spec_modify','vi_spec_inspect','vi_design_register','vi_evolution','vi_selection','vi_export')) {
 cat('\nHELP ',n,'\n'); print(args(get(n))); h<-help(n,package='VisualizationIntelligence'); if(length(h)) cat(tools::Rd2txt(utils:::.getHelpFile(h)))
}
for(id in c('mathematical','inquiry','geometry')) {cat('\nINPUT',id,'\n');str(load_inputs(id));cat(readLines(paste0('../inputs/',id,'-manifest.json')),sep='\n')}
