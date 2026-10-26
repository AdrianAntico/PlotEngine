source('bootstrap.R')
for(id in c('ranking','measurement','structural')) {d<-vi_discover(intent=paste(id,'package returns'),compact=TRUE,executable=TRUE);saveRDS(d,paste0(id,'-discovery.rds'));print(d)}
for(n in c('vi_spec','vi_spec_modify','vi_spec_patch','vi_export','vi_evolution','vi_customize')) {cat('\nHELP',n,'\n');h<-help(n,package='VisualizationIntelligence');cat(tools::Rd2txt(utils:::.getHelpFile(h)))}
