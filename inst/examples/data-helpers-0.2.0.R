# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
raw <- data.table(group=c("B","A","B","A"), value=c(2,NA,4,8))
summary <- vi_group_statistics(raw,"group",
  list(total=list(column="value",method="sum"), observed=list(column="value",method="n_observed")),
  missing="omit",units=c(value="mg"),source=list(id="descriptive-example"))
summary <- vi_order_categories(summary,"group",c("B","A"))
stopifnot(identical(summary$data$total,c(6,8)))
chart <- vi_bars(summary,"group","total")
stopifnot(inherits(vi_widget(chart),"htmlwidget"))
wide <- data.table(day=as.Date(c("2024-02-29","2024-03-01")),a=c(1,NA),b=c(2,4))
long <- vi_prepare_series(wide,"day",c("a","b"),units=c(a="mg",b="mg"))
stopifnot(identical(vi_pivot_wider(long$data,"day","series","value"),wide))
# Grouped long series must be deliberately split/mapped by consumers, never silently joined.
calendar <- vi_calendar_groups(vi_missing_indicators(wide,"a"),"day","month","month")
stopifnot(identical(calendar$a_missing,c(FALSE,TRUE)))
# Supplied asymmetric uncertainty is retained; no interval is estimated here.
supplied <- vi_prepare_data(data.table(x=1:2,y=c(10,12),lo=c(1,2),hi=c(3,5)),
 list(source=list(id="analytical-owner"),uncertainty=list(list(id="I",target=vi_ref("y"),
 lower=vi_ref("lo"),upper=vi_ref("hi"),kind="prediction",level=.8,source_ref="analytical-owner"))))
stopifnot(inherits(vi_widget(vi_uncertainty(vi_missing_indicators(supplied,"y"),"x","y","I")),"htmlwidget"))
# Supplied residuals and density coordinates remain mathematical-owner outputs.
residual <- vi_prepare_data(data.table(x=1:3,y=c(-1,0,2)),list(source=list(id="model-owner"),limitations="supplied residuals"))
stopifnot(inherits(vi_widget(vi_diagnostic(residual,"x","y","residuals")),"htmlwidget"))
density <- vi_prepare_distribution(data.table(x=c(0,1,2),y=c(.1,.4,.2)),"density",list(method="owner supplied"))
stopifnot(inherits(vi_widget(vi_distribution(density,"density")),"htmlwidget"))
print(vi_column_info(wide))
