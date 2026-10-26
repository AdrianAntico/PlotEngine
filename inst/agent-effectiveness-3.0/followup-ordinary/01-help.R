source('bootstrap.R')
cat('INPUTS\n'); str(inputs)
for (topic in c('vi_discover','vi_spec','vi_spec_modify','vi_spec_patch','vi_board','vi_design_register','vi_design','vi_export','vi_spec_render','vi_selection')) {
cat('\nHELP ',topic,'\n'); h <- help(topic,package='VisualizationIntelligence'); if(length(h)) cat(tools::Rd2txt(utils:::.getHelpFile(h)))
}
