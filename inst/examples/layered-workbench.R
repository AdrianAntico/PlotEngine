# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript layered-workbench.R NEW_EXPORT_DIRECTORY
library(PlotEngine)
library(data.table)
d<-data.table(month=as.Date(c("2026-01-01","2026-02-01","2026-03-01","2026-04-01","2026-05-01","2026-06-01")),
 observed=c(91,106,103,121,119,132),forecast=c(94,102,109,117,124,133),
 rate=c(.22,.24,.23,.27,.28,.3),lower=c(82,91,98,103,109,116),upper=c(106,114,121,133,140,151))
metadata<-list(source=list(id="Illustrative supplied forecast"),
 uncertainty=list(list(id="prediction80",target=vi_ref("forecast"),lower=vi_ref("lower"),
 upper=vi_ref("upper"),kind="prediction",level=.8)))
mixed<-vi_chart_layers(d,"month",list(
 vi_layer("observed","bar",name="Observed",color="#0f6f78",bar_width=24,labels=FALSE),
 vi_layer("forecast","line",name="Forecast",color="#ea9800",line_type="dashed",line_width=3),
 vi_layer("rate","line",axis="right",name="Conversion",color="#a855f7",symbol="diamond",line_width=2)),
 intervals=list(vi_interval("forecast","prediction80",connect=TRUE)),metadata=metadata,
 title="Supplied forecast and conversion",x_label="Month",y_label="Supplied units",
 secondary_label="Conversion ratio",y_min=0,y_max=170,x_rotate=20,legend="bottom",font_size=13,tooltip_digits=2)
mixed<-vi_reference(mixed,120,series="forecast",labels="Supplied target")
long<-data.table(month=rep(d$month,2),channel=rep(c("Direct","Partner"),each=6),
 supplied=c(32,35,40,43,45,48,18,21,23,25,28,30))
stacked<-vi_bar(long,"month","supplied",group="channel",stack=TRUE,
 title="Supplied channel contributions",x_label="Month",y_label="Supplied units",
 palette=c("#0f6f78","#e9a137"),labels=FALSE,legend="bottom",bar_width=28)
# Normal constructor plus one reusable mixed layer, without a preparation object.
compact<-vi_bar(d,"month","observed",layers=list(vi_layer("rate","line",axis="right",
 color="#a855f7",line_type="dotted",symbol="diamond")),secondary_label="Conversion ratio",
 title="One constructor, one extra layer",labels=FALSE,legend="bottom",bar_width=26)
board<-vi_board(list(Forecast=vi_panel(mixed,height="600px"),
 Contributions=vi_panel(stacked,height="600px"),Compact=vi_panel(compact,height="600px")),columns=1)
args<-commandArgs(trailingOnly=TRUE)
if(length(args))vi_export(board,args[[1]],title="Supplied analytical layers") else vi_board_html(board)
