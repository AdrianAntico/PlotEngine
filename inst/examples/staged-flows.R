# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
source(system.file("examples","staged-flows","workflow.R",package="PlotEngine"))
a<-commandArgs(trailingOnly=TRUE);b<-vi_board(staged_flow_views(),columns=1)
if(length(a))vi_export(b,a[[1]],title="Supplied staged cohort flows") else vi_board_html(b)
