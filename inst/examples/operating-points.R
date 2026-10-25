library(VisualizationIntelligence)
source(system.file("examples","operating-points","workflow.R",package="VisualizationIntelligence"))
fixture<-operating_fixture()
widgets<-lapply(names(fixture$builders),function(n)vi_panel(vi_evolution(fixture$builders[[n]],fixture$frames,
 playback_group="operating-points",elementId=paste0("operating-",n)),height="490px"))
board<-vi_board(widgets,columns=3)
a<-commandArgs(trailingOnly=TRUE)
if(length(a))vi_export(board,a[[1]],title="Supplied model operating points") else vi_board_html(board)
