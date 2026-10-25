# Installed example: Rscript phase-explorer.R [NEW_EXPORT_DIRECTORY]
library(VisualizationIntelligence)
source(system.file("examples","phase-explorer","workflow.R",package="VisualizationIntelligence"))
fixture <- phase_fixture()
widgets <- lapply(names(fixture$builders),function(name) vi_panel(
 vi_evolution(fixture$builders[[name]],fixture$frames,playback_group="supplied-phase",
  elementId=paste0("phase-",name),interval=900),height="440px"))
names(widgets)<-c("Phase space","State x through time","State y through time")
board <- vi_board(widgets,columns=1)
args<-commandArgs(trailingOnly=TRUE)
if(length(args))vi_export(board,args[[1]],title="Supplied phase-space states") else vi_board_html(board)
