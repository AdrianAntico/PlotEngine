source('bootstrap.R')
print(str(inputs))
print(vi_discover())
for(n in c('vi_discover','vi_spec','vi_spec_modify','vi_spec_render','vi_export','vi_design_registry','vi_board')) {
cat('\nHELP ',n,'\n'); h <- help(n, package='VisualizationIntelligence'); if(length(h)) cat(tools::Rd2txt(utils:::.getHelpFile(h)))
}
