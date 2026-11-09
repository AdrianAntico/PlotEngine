# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
d <- data.table(week=rep(1:2,each=4), region=rep(c("North","North","South","South"),2), value=c(2,4,10,20,3,5,11,21))
s <- vi_data_settings("aggregate",by=c("week","region"),statistics=list(total=list(column="value",method="sum")),missing="reject")
p <- vi_prepare_plot_data(d,"week","total",series="region",settings=s,metadata=list(source=list(id="illustrative")))
stopifnot(identical(p$data$total,c(6,30,8,32)))
chart <- vi_grouped(p,"week","total",x_type="value")
stopifnot(length(vi_plot_option(chart)$series)==2L)
