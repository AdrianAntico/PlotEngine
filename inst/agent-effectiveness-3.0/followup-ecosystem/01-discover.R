source('bootstrap.R')
print(names(inputs))
print(str(inputs, max.level=2))
print(vi_discover())
for (n in c('vi_discover','vi_spec','vi_spec_render','vi_design_register','vi_design_registry','vi_export')) {cat('\nHELP ',n,'\n'); print(tools::Rd2txt(utils:::.getHelpFile(help(n, package='VisualizationIntelligence'))))}
