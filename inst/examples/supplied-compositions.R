# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
source(system.file("examples","supplied-compositions","workflow.R",package="PlotEngine"))
board<-vi_board(list(Reference=composition_chart(),Alternative=composition_chart("Alternative")),columns=2)
a<-commandArgs(trailingOnly=TRUE)
if(length(a))vi_export(board,a[[1]],title="Supplied three-component compositions") else vi_board_html(board)
