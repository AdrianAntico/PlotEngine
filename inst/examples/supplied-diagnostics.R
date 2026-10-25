# Rscript supplied-diagnostics.R NEW_EXPORT_DIRECTORY
library(VisualizationIntelligence)
source(system.file("examples","supplied-diagnostics","workflow.R",package="VisualizationIntelligence"))
b<-vi_board(lapply(diagnostic_views(),function(c)vi_panel(vi_widget(c),height="420px")),columns=2,link="supplied-diagnostics")
a<-commandArgs(trailingOnly=TRUE)
if(length(a))vi_export(b,a[[1]],title="Explore supplied model diagnostics") else vi_board_html(b)
