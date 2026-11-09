# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript supplied-diagnostics.R NEW_EXPORT_DIRECTORY
library(PlotEngine)
source(system.file("examples","supplied-diagnostics","workflow.R",package="PlotEngine"))
b<-vi_board(lapply(diagnostic_views(),function(c)vi_panel(vi_widget(c),height="420px")),columns=2)
a<-commandArgs(trailingOnly=TRUE)
if(length(a))vi_export(b,a[[1]],title="Explore supplied model diagnostics") else vi_board_html(b)
