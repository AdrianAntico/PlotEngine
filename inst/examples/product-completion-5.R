# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Clean installed session: source(system.file("examples", "product-completion-5.R",
# package="PlotEngine")); product_completion_5("my-analysis")
product_completion_5 <- function(directory) {
 vi_config(trust = TRUE)
 helper<-new.env(parent=environment())
 sys.source(system.file("examples","product-completion-4.R",package="PlotEngine"),envir=helper)
 views<-helper$product_completion_4(file.path(directory,"foundation"))
 # Reopen the editable report, apply shared named edits, and export local assets.
 report<-vi_open(file.path(directory,"foundation","editable.rds"))
 report<-vi_customize(report,font_family=NULL,description="Prepared analytical views with shared presentation")
 vi_save(report,file.path(directory,"report.rds"))
 vi_export(report,file.path(directory,"report"))
 # Repeat styling, clear prior choices, then bind a callback through the same API.
 player<-vi_customize(views$player,font_family="Georgia",font_size=19)
 player<-vi_customize(player,font_family=NULL,font_size=NULL)
 player<-vi_customize(player,on_hover=htmlwidgets::JS("function(p){window.viHoveredEntity=p.name;}"))
 vi_save(player,file.path(directory,"player.rds"))
 reopened<-vi_customize(vi_open(file.path(directory,"player.rds")),title="Editable supplied-time playback")
 vi_export(reopened,file.path(directory,"player"))
 invisible(list(report=report,player=reopened,ordinary=views$ordinary,process=views$process,surface=views$surface))
}
