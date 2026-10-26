source('bootstrap.R')
print(vi_discover())
print(names(inputs)); str(inputs)
for(n in c('vi_discover','vi_spec','vi_spec_render','vi_spec_modify','vi_export','vi_design_register','vi_selection')) {
 cat('\nHELP:',n,'\n'); h<-help(n,package='VisualizationIntelligence'); if(length(h))cat(tools::Rd2txt(utils:::.getHelpFile(h)))
}
