# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript analytical-lineage.R NEW_EXPORT_DIRECTORY
library(PlotEngine)
source(system.file("examples","analytical-lineage","workflow.R",package="PlotEngine"))
f<-lineage_fixture();i<-vi_frame_index(f$frames,data.frame(scenario="observed",time=8))
parts<-list(Lineage=vi_panel(vi_evolution(f$scene,f$process,index=i,playback_group="lineage-states",elementId="lineage-process"),height="630px"))
for(n in names(f$builders))parts[[n]]<-vi_panel(vi_evolution(f$builders[[n]],f$frames,index=i,playback_group="lineage-states",show_controls=FALSE,elementId=paste0("lineage-",n)),height="390px")
b<-vi_board(parts,columns=1)
a<-commandArgs(trailingOnly=TRUE)
if(length(a))vi_export(b,a[[1]],title="Supplied analytical lineage through time") else vi_board_html(b)
