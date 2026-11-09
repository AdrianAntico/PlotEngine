# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# library(PlotEngine)
# source(system.file("examples", "product-maturity-6.R", package="PlotEngine"))
# product_maturity_6("my-analysis")
product_maturity_6 <- function(directory) {
 vi_config(trust = TRUE)
 helper<-new.env(parent=environment())
 sys.source(system.file("examples","product-completion-5.R",package="PlotEngine"),envir=helper)
 advanced<-helper$product_completion_5(file.path(directory,"advanced"))
 supplied<-data.frame(region=c("North","Central","South"),value=c(1,1+.Machine$double.eps,3))
 ordinary<-Bars(supplied,"region","value",TitleParams=TitleParams(text="Supplied values"),on_click=htmlwidgets::JS("function(p){window.viSelectedRegion=p.name;}"))
 layout<-vi_layout(list(ordinary,Lines(supplied,"region","value")))
 layout<-vi_customize(layout,title="Editable prepared-data views",font_family="Georgia")
 saved<-file.path(directory,"editable","layout.rds")
 vi_save(layout,saved) # Missing parents are created; caller data are not prepared again.
 reopened<-vi_customize(vi_open(saved),font_family=NULL)
 vi_export(reopened,file.path(directory,"portable","layout"))
 invisible(list(layout=reopened,report=advanced$report,player=advanced$player,
                surface=advanced$surface,process=advanced$process))
}
