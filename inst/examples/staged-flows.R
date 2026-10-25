library(VisualizationIntelligence)
source(system.file("examples","staged-flows","workflow.R",package="VisualizationIntelligence"))
a<-commandArgs(trailingOnly=TRUE);b<-vi_board(staged_flow_views(),columns=1)
if(length(a))vi_export(b,a[[1]],title="Supplied staged cohort flows") else vi_board_html(b)
