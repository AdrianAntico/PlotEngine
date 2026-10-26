source('bootstrap.R')
for(id in c('survey','financial','probability')) {d<-vi_discover(intent=id,compact=TRUE,executable=TRUE); saveRDS(d,paste0(id,'-discovery.rds'));print(d)}
for(n in c('vi_spec','vi_spec_patch','vi_spec_modify','vi_design','vi_design_register','vi_export','vi_save')) print(args(get(n)))
p<-system.file('HUMAN_AGENT_EXPERIENCE.md',package='VisualizationIntelligence');cat(readLines(p),sep='\n')
