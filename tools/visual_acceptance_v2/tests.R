args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));library(VisualizationIntelligence)
for(file in c('test-theme-secondary-axes.R','test-responsive-parallel.R','test-scientific-theme-labels.R','test-theme-transitions.R','test-responsive-native-edits.R'))testthat::test_file(file.path('tests/testthat',file),stop_on_failure=TRUE)
