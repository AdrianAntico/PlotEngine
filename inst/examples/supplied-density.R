# Run after installing this checkout: Rscript supplied-density.R NEW_EXPORT_DIRECTORY
library(VisualizationIntelligence)
source(system.file("examples","supplied-density","workflow.R",package="VisualizationIntelligence"))
board<-density_board(NULL)
a<-commandArgs(trailingOnly=TRUE)
if(length(a))vi_export(board,a[[1]],title="Compare supplied density profiles") else vi_board_html(board)
# Selected scenario: density_board("alternative"). No estimation or normalization.
