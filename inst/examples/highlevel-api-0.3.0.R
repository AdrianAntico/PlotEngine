# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Eight executable public API tasks; uses the installed package only.
# Set VI_API_EXAMPLE_OUTPUT to retain the local HTML/RDS gallery outside tempdir().
library(PlotEngine)
library(data.table)
products<-data.table::data.table(product=factor(c("Cedar","Pine","Maple","Birch"),levels=c("Cedar","Pine","Maple","Birch")),revenue=c(12450,10820,15200,9650))
weekly<-data.table::data.table(week=as.Date("2026-08-03")+rep(c(0,7,14),each=4),region=rep(c("North","North","South","South"),3),orders=c(32,28,24,31,34,31,30,32,38,36,33,35))
quarters<-data.table::data.table(quarter=c("Q1","Q2","Q3","Q4"),revenue=c(100000,115000,128000,121000),conversion=c(.18,.22,.24,.21))
monthly<-data.table::data.table(month=c("July","August","September","October"),actual=c(85000,93000,98000,101000),planned=c(88000,92000,97000,103000))
source_id<-list(id="illustrative-commercial-planning-fixtures",currentness="illustrative")
network<-vi_prepare_network(data.table::data.table(id=c("allocation","search","events","qualified"),label=c("Budget","Search","Events","Qualified")),data.table::data.table(source=c("allocation","allocation","search","events"),target=c("search","events","qualified","qualified"),flow=c(600,400,600,400)),metadata=list(source=source_id,units=list(list(ref=vi_ref("flow","links"),unit="USD"))))
advanced<-list(orient="vertical",nodeAlign="justify",nodeGap=22,levels=list(list(depth=0,itemStyle=list(color="#1763b1"))))
metadata<-function(units)list(source=source_id,units=lapply(names(units),function(n)list(ref=vi_ref(n),unit=unname(units[[n]]))))
recipes<-list(
bar=quote(vi_create(products,"product","revenue",metadata=metadata(c(revenue="USD")))),
grouped=quote(vi_create(weekly,"week","orders",type="line",group="region",mode="aggregate",method="sum",missing="reject",metadata=metadata(c(orders="count")))),
mixed=quote(vi_create(quarters,"quarter",c("revenue","conversion"),type=c("bar","line"),y_axis=c(0L,1L),metadata=metadata(c(revenue="USD",conversion="ratio")),config=vi_config(secondary_axis=vi_axis("Conversion (ratio)")))),
presentation=quote(vi_create(products,"product","revenue",metadata=metadata(c(revenue="USD")),title="Revenue planning review",theme="paper",palette=c("#145b7d","#df8f36"),labels=TRUE,config=vi_config(font_size=15,background="#fffdf6",foreground="#223044",x_axis=vi_axis("Product line",rotate=20,grid=FALSE),y_axis=vi_axis("Revenue (USD)",grid=FALSE),legend=vi_legend("bottom"),tooltip=vi_tooltip(digits=0)))),
styles=quote(vi_create(monthly,"month",c("actual","planned"),type="line",metadata=metadata(c(actual="USD",planned="USD")),config=vi_config(series=list(actual=vi_series_style("#145b7d",width=4),planned=vi_series_style("#b74d35",width=2,dash="dashed",symbol="diamond"))))),
reuse=quote({cfg<-vi_config(theme="midnight",palette=c("#67b7ff","#fbbf24"),font_size=14,title="Shared planning style");before<-serialize(cfg,NULL);a<-vi_create(products,"product","revenue",metadata=metadata(c(revenue="USD")),config=cfg);b<-vi_create(monthly,"month","actual",metadata=metadata(c(actual="USD")),config=cfg,title="Local planning title");stopifnot(identical(before,serialize(cfg,NULL)));list(first=a,second=b)}),
recovery=quote({bad<-tryCatch(vi_create(products,"product","revenue",config=vi_config(font_size=-2)),error=identity);conflict<-tryCatch(vi_create(products,"product","revenue",mode="retain",method="sum"),error=identity);stopifnot(inherits(bad,"vi_parameter_error"),inherits(conflict,"error"));vi_create(products,"product","revenue",config=vi_config(font_size=14))}),
specialized=quote(vi_configure(vi_sankey(network,weight="flow",label="label"),title="Supplied acquisition flows",config=vi_config(native_series=advanced)))
)
out <- Sys.getenv("VI_API_EXAMPLE_OUTPUT", file.path(tempdir(), "vi-api-0.3.0"))
dir.create(out, recursive = TRUE, showWarnings = FALSE)
for (task in names(recipes)) {
  x <- eval(recipes[[task]])
  selected <- if (task == "reuse") x else list(chart = x)
  for (part in names(selected)) {
    key <- paste(task, part, sep = "-")
    chart <- selected[[part]]
    saveRDS(chart, file.path(out, paste0(key, ".rds")))
    reopened <- readRDS(file.path(out, paste0(key, ".rds")))
    stopifnot(identical(vi_plot_option(chart), vi_plot_option(reopened)),
              identical(chart$prepared$metadata, reopened$prepared$metadata))
    vi_save(reopened, file.path(out, paste0(key, ".html")))
  }
}
message("Saved eight tasks (nine charts) under ", normalizePath(out))
