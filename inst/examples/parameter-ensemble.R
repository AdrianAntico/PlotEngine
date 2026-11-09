# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript parameter-ensemble.R OUTPUT_DIRECTORY
library(PlotEngine)
library(data.table)
fixtures<-system.file("examples","parameter-ensemble",package="PlotEngine")
draws<-fread(file.path(fixtures,"draws.csv"));domains<-fread(file.path(fixtures,"domains.csv"))
variables<-domains$variable;cohorts<-unique(draws$cohort);palette<-c("#2563eb","#d97706")
make_views<-function(cohort="All",x="rate",y="loss") {
 selected_cohort<-cohort
 d<-if(cohort=="All")draws else draws[draws$cohort==selected_cohort]
 colors<-palette[match(unique(d$cohort),cohorts)]
 meta<-list(source=list(id="illustrative supplied parameter ensemble"),cohort_filter=cohort,
   meaning="Owner-supplied parameter candidates; no fitting or posterior inference in VI",domains=as.data.frame(domains))
 axes<-lapply(seq_len(nrow(domains)),function(i)list(dim=i-1L,name=domains$label[i],type="value",min=domains$min[i],max=domains$max[i]))
 ensemble<-vi_parallel(d,variables,id="draw",group="cohort",title="Supplied multivariate parameter ensemble",
   palette=colors,line_width=2,opacity=.65,native=list(parallelAxis=axes),metadata=meta)
 dx<-domains[variable==x];dy<-domains[variable==y]
 pair<-vi_scatter(d,x,y,color_by="cohort",label_by="draw",tooltip_fields=c("draw","cohort",variables),
   color_scale=colors,title="Inspect a supplied parameter pair",x_label=dx$label,y_label=dy$label,
   x_min=dx$min,x_max=dx$max,y_min=dy$min,y_max=dy$max,metadata=meta)
 list(ensemble=ensemble,pair=pair)
}
a<-commandArgs(trailingOnly=TRUE);out<-if(length(a))a[1] else "parameter-ensemble-output"
dir.create(out,showWarnings=FALSE,recursive=TRUE)
v<-make_views();htmltools::save_html(vi_board_html(vi_board(v,columns=1)),file.path(out,"parameter-ensemble.html"))
saveRDS(v,file.path(out,"parameter-ensemble.rds"))
stopifnot(isTRUE(all.equal(v,readRDS(file.path(out,"parameter-ensemble.rds")))))
