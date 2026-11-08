# Run with installed PlotEngine. CSVs are illustrative display fixtures.
library(PlotEngine)
args<-commandArgs(trailingOnly=TRUE);out<-args[[1]];dir.create(out,recursive=TRUE,showWarnings=FALSE)
here<-args[[2]];d<-data.table::fread(file.path(here,"area.csv"));m<-data.table::fread(file.path(here,"heatmap.csv"))
plots<-list(
 area_gradient=Areas(
     data=d,
     x="step",
     y="alpha",
     theme="nocturne",
     TitleParams=TitleParams(text="A luminous supplied signal")
 ),
 area_overlap=vi_customize(
     Areas(
     data=d,
     x="step",
     y=c("alpha","beta","gamma"),
     theme="aurora",
     TitleParams=TitleParams(text="Three supplied signals")
 ),
     fill_opacity=.55,
     area_gradient=TRUE
 ),
 area_stack=vi_customize(
     Areas(
     data=d,
     x="step",
     y=c("beta","gamma"),
     SeriesParams=SeriesParams(stack="total"),
     theme="copper",
     TitleParams=TitleParams(text="Supplied composition")
 ),
     fill_opacity=.8,
     area_gradient=FALSE
 ),
 heat_diverging=Heatmap(
     data=m,
     x="period",
     y="feature",
     value="intensity",
     domain=c(-1,1),
     palette=c("#3182bd","#F8FAFC","#ef6a55"),
     theme="nocturne",
     TitleParams=TitleParams(text="Signed supplied matrix"),
     height=540
 ),
 heat_editorial=Heatmap(
     data=m,
     x="period",
     y="feature",
     value="intensity",
     domain=c(-1,1),
     theme="editorial",
     TitleParams=TitleParams(text="A temporal matrix"),
     height=540
 ),
 heat_annotated=Heatmap(
     data=m[period%in%c("Jan","Feb","Mar","Apr")],
     x="period",
     y="feature",
     value="intensity",
     domain=c(-1,1),
     theme="copper",
     TitleParams=TitleParams(text="Supplied cell values"),
     labels=TRUE,
     height=540
 ))
for(n in names(plots)){
 p<-plots[[n]];vi_save(p,file.path(out,paste0(n,".rds")));q<-vi_open(file.path(out,paste0(n,".rds")));stopifnot(isTRUE(all.equal(vi_plot_option(p),vi_plot_option(q),tolerance=0)));vi_save(q,file.path(out,paste0(n,".html")))
}
cat("Installed R6 examples save/reopen/export equal; no mathematical estimates\n")
