# Rscript response-surface.R NEW_EXPORT_DIRECTORY
library(PlotEngine)
source(system.file("examples","response-surface","workflow.R",package="PlotEngine"))
b<-vi_board(lapply(response_views(),function(c)vi_panel(vi_render(c),height="470px")),columns=2)
a<-commandArgs(trailingOnly=TRUE)
if(length(a))vi_export(b,a[[1]],title="Supplied response surface and exact cross-sections") else vi_board_html(b)
