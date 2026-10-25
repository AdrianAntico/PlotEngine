library(VisualizationIntelligence)
source(system.file("examples","hierarchy-intervals","workflow.R",package="VisualizationIntelligence"))
a<-commandArgs(trailingOnly=TRUE);b<-vi_board(hierarchy_interval_views(),columns=1)
if(length(a))vi_export(b,a[[1]],title="Supplied hierarchy and companion uncertainty") else vi_board_html(b)
