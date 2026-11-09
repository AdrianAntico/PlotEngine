# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
source(system.file("examples","transport-3d","workflow.R",package="PlotEngine"))
f<-transport_fixture();i<-vi_frame_index(f$frames$vectors,data.frame(scenario="Observed",time=4))
views<-lapply(names(f$builders),function(n)vi_evolution(f$builders[[n]],f$frames[[n]],index=i,show_controls=n=="vectors",playback_group="supplied-transport",elementId=paste0("transport-",n)))
board<-vi_board(views,columns=2)
a<-commandArgs(trailingOnly=TRUE)
if(length(a))vi_export(board,a[[1]],title="Supplied 3D transport snapshots") else vi_board_html(board)
