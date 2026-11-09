# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
raw <- data.table(group=c("A","B","A"),value=c(3,2,5))
summary <- vi_group_summary(raw,by="group",measure="value",method="sum",missing="reject")
prepared <- vi_prepare_data(summary,list(roles=list(x=vi_ref("group"),y=vi_ref("value")),units=list(list(ref=vi_ref("value"),unit="USD")),source=list(id="supplied-example")))
stopifnot(identical(summary$value,c(8,2)),identical(raw$value,c(3,2,5)))
payload <- vi_data_payload(prepared,id="summary")
widget <- vi_render(list(xAxis=list(type="category"),yAxis=list(type="value",name="USD"),series=list(list(type="bar",encode=list(x="group",y="value")))),payload)
stopifnot(identical(widget$x$option$dataset$source$value,c(8,2)))
# Retain prepared alongside widget: the widget is not the scientific result.
list(prepared=prepared,widget=widget)
