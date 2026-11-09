# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript surface-views.R [OUTPUT_DIRECTORY]
library(PlotEngine)
library(data.table)
cells<-fread(system.file("examples","surface-views","cells.csv",package="PlotEngine"))
xs<-c(.1,.2,.3,.4,.5);ys<-c(-2,-1,0,1,2)
make_views<-function(result="density",at_x=.3,at_y=0) {
 selected_result<-result;d<-cells[cells$result==selected_result]
 density<-identical(result,"density")
 vi_surface_views(d,"rate","shift","value",x_values=xs,y_values=ys,at_x=at_x,at_y=at_y,
   x_label="Supplied rate",y_label="Supplied shift",value_label=if(density)"Supplied joint density" else "Supplied intervention elasticity",
   domain=if(density)c(0,.6) else c(-1,1),palette=if(density)c("#f1f5f9","#60a5fa","#172554") else c("#2563eb","#f8fafc","#dc2626"),
   metadata=list(source=list(id="illustrative upstream field results"),result=result,
     units=list(rate="1/day",shift="units",value=if(density)"supplied density units" else "dimensionless elasticity"),
     note="Supplied illustrative results; VI performs no fitting, normalization, differentiation or interpolation"))
}
a<-commandArgs(trailingOnly=TRUE);out<-if(length(a))a[1] else "surface-output";dir.create(out,recursive=TRUE,showWarnings=FALSE)
views<-make_views();htmltools::save_html(vi_board_html(vi_board(views,columns=1)),file.path(out,"surface.html"))
saveRDS(views,file.path(out,"surface.rds"));stopifnot(isTRUE(all.equal(views,readRDS(file.path(out,"surface.rds")))))
