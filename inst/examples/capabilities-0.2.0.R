# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Complete installed-package examples. All quantities are literal illustrative inputs,
# not fitted models, scientific evidence or simulated estimators.
library(PlotEngine)
meta <- function(id,units=NULL) list(source=list(id=id),currentness="unknown",units=units,limitations="Literal illustrative inputs; scientific authority not asserted")
u <- function(columns,unit)lapply(columns,function(n)list(ref=vi_ref(n),unit=unit))
report <- vi_theme("report")
midnight <- vi_theme("midnight",font_size=13)

nodes <- data.frame(id=c("in","research","delivery","out"),label=c("Inbound","Research","Delivery","Complete"),x=c(0,1,1,2),y=c(1,0,2,1))
links <- data.frame(source=c("in","in","research","delivery"),target=c("research","delivery","out","out"),flow=c(7.25,4.75,7.25,4.75))
network <- vi_prepare_network(nodes,links,meta("illustrative-flow-network"))
hierarchy <- vi_prepare_hierarchy(data.frame(id=c("root","research","delivery","lab","field","local","remote"),parent=c(NA,"root","root","research","research","delivery","delivery"),label=c("Budget","Research","Delivery","Lab","Field","Local","Remote"),value=c(100,40,60,25,15,35,25)),roots="root",additive=TRUE,metadata=meta("illustrative-additive-allocation",u("value","USD")))
prices <- vi_prepare_data(data.frame(day=as.Date(c("2026-01-02","2026-01-05","2026-01-06","2026-01-07")),open=c(102,108,105,112),close=c(108,104,111,109),low=c(100,102,103,107),high=c(110,110,114,114)),meta("illustrative-market-summary",u(c("open","close","low","high"),"USD")))
cells <- vi_prepare_data(data.frame(week=factor(c("W1","W2","W3","W4","W1","W2","W4"),levels=c("W1","W2","W3","W4")),region=factor(c("North","North","North","North","South","South","South"),levels=c("North","South")),difference=c(-2,1,3,NA,0,-1,4)),meta("illustrative-categorical-cells",u("difference","USD")))
stages <- vi_prepare_data(data.frame(stage=c("Visit","Start","Verify","Complete"),volume=c(1000,680,520,210)),meta("illustrative-stage-counts",u("volume","count")))
indicator <- vi_prepare_data(data.frame(label="Temperature",temperature=-10),meta("illustrative-temperature",u("temperature","degC")))
wide <- vi_prepare_data(data.frame(quarter=c("Q1","Q2","Q3","Q4"),actual=c(80,110,128,105),planned=c(90,100,120,115),margin=c(.18,.23,.26,.21)),meta("illustrative-mixed-composition",c(u(c("actual","planned"),"USD"),u("margin","ratio"))))
long <- vi_prepare_series(data.frame(week=c("W1","W2","W3"),North=c(7,NA,9),South=c(6,7,10)),id="week",measure=c("North","South"),units=c(North="count",South="count"),metadata=meta("illustrative-grouped-series"))
interval_meta <- meta("illustrative-supplied-forecast",u(c("estimate","observed","lower","upper"),"USD"))
interval_meta$uncertainty <- list(list(id="prediction",target=vi_ref("estimate"),lower=vi_ref("lower"),upper=vi_ref("upper"),kind="prediction",level=.8))
forecast <- vi_prepare_data(data.frame(step=1:6,estimate=c(10,12,13,16,15,18),observed=c(9,12,12,NA,16,17),lower=c(8,10,NA,14,13,15),upper=c(12,15,NA,19,17,21)),interval_meta)

examples <- list(
 sankey=vi_sankey(network,weight="flow",label="label",title="Supplied flows",theme=report),
 network=vi_network(network,label="label",weight="flow",layout="none",x="x",y="y",title="Stable identities and supplied positions",theme=midnight),
 treemap=vi_treemap(hierarchy,label="label",title="Supplied additive allocation",theme=report),
 sunburst=vi_sunburst(hierarchy,label="label",title="Hierarchy as nested rings",theme=midnight),
 candlestick=vi_candlestick(prices,"day",title="Supplied OHLC / green rises, red falls",theme=report,series_options=list(itemStyle=list(color="#09846f",color0="#b33d53",borderColor="#09846f",borderColor0="#b33d53"))),
 funnel=vi_funnel(stages,"stage","volume",title="Supplied stage volumes / original order",theme=report),
 gauge=vi_gauge(indicator,"temperature",min=-40,max=60,label="label",title="Explicit indicator domain",theme=midnight,series_options=list(detail=list(formatter="{value} degC"))),
 heatmap=vi_heatmap(cells,"week","region","difference",domain=c(-3,4),colors=c("#1763b1","#f8fafc","#d87913"),title="Supplied cell differences / gaps retained",theme=report),
 grouped=vi_grouped(long,"week","value",type="line",title="Prepared long groups / no cross-group line",theme=report),
 mixed=vi_annotation(vi_reference(vi_compose(wide,"quarter",list(vi_series("actual","bar"),vi_series("planned","line"),vi_series("margin","area",axis=1L)),title="Reusable mixed components and two units",theme=report),100,series="actual",labels="Supplied target",options=list(lineStyle=list(color="#7654a7",type="dashed"))),"Q3",128,"Supplied peak",series="actual"),
 interval=vi_compose(forecast,"step",list(vi_series("estimate","line"),vi_series("observed","scatter")),intervals=list(vi_interval("estimate","prediction",connect=TRUE)),x_type="value",title="Supplied prediction interval with a gap",theme=report)
)
# Reuse one object across visual contexts; values/mappings/source metadata are retained.
examples$heatmap_dark <- vi_style(examples$heatmap,midnight)
examples$mixed_paper <- vi_style(examples$mixed,vi_theme("paper",font_size=13,axis=list(axisLabel=list(rotate=15))))
examples$grouped_area <- vi_grouped(long,"week","value",type="area",stack=TRUE,title="Explicit signed stacking of prepared groups",theme=report)
small_multiples <- vi_layout(examples[c("sankey","heatmap","mixed","gauge")],ncol=2,height=450)
# The owned board consumes retained charts directly; no second layout engine.
linked_board <- vi_board(list(
 vi_panel(examples$grouped,height="420px"),
 vi_panel(vi_style(examples$grouped,midnight),height="420px")),
 columns=2,link="vi-020-prepared-groups")
