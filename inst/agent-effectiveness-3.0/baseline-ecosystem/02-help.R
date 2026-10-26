source('bootstrap.R')
str(inputs)
for (topic in c('vi_discover','vi_spec','vi_experience_tables','vi_design_registry','vi_spec_modify','vi_export')) {
 cat('\nHELP:',topic,'\n'); h<-help(topic,package='VisualizationIntelligence'); if(length(h))cat(tools::Rd2txt(utils:::.getHelpFile(h)))
}
print(vi_discover('ranking package returns point order best probabilities expected ranks pair comparisons copula intervals'))
