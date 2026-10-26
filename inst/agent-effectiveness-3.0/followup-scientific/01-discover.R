source('bootstrap.R')
print(names(inputs))
str(inputs,max.level=2)
print(vi_discover())
for(n in c('vi_discover','vi_spec','vi_spec_render','vi_design_register','vi_selection')) {cat('\nHELP ',n,'\n'); cat(tools::Rd2txt(utils:::.getHelpFile(help(n,package='VisualizationIntelligence'))))}
