# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
source(system.file("examples","joint-posterior","workflow.R",package="PlotEngine"))
v<-posterior_views();board<-vi_board(v,columns=2)
a<-commandArgs(trailingOnly=TRUE)
if(length(a))vi_export(board,a[[1]],title="Supplied joint posterior and marginals") else vi_board_html(board)
