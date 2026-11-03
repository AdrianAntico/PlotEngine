.libPaths(c('.qualification/v4/r-integration',.libPaths()));library(VisualizationIntelligence);library(data.table)
args<-commandArgs(TRUE);root<-if(length(args))args[[1]] else '.qualification/v4/browser/after/r';dir.create(root,recursive=TRUE,showWarnings=FALSE)
d<-data.table(id=c('root','north','south','east','west'),label=c('Supplied regional network','Northern operations','Southern operations','Eastern observations','Western observations'),parent=c(NA,'root','root','north','south'))
for(theme in c('nocturne','studio','editorial','journal')){c<-Tree(d,label='label',theme=theme);p<-file.path(root,paste0(theme,'.rds'));vi_save(c,p,overwrite=TRUE);vi_export(vi_open(p),file.path(root,paste0('tree-',theme)))}
d<-as.data.table(jsonlite::fromJSON('tools/visual_acceptance/parallel-data.json'));vi_export(Parallel(d,names(d)[1:10],height=650),file.path(root,'parallel'))
for(f in c('test-tree-label-reading.R','test-native-families.R','test-theme-integrity-v3.R','test-responsive-parallel.R'))testthat::test_file(file.path('tests/testthat',f),stop_on_failure=TRUE,reporter='summary')
