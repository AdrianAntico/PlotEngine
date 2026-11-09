# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript supplied-facets.R NEW_EXPORT_DIRECTORY
library(PlotEngine);library(data.table)
d<-data.table(region=c("North","North","South","South","South","West","West"),
 month=c("Jan","Feb","Feb","Mar","Mar","Jan","Mar"),channel=c("Direct","Partner","Direct","Direct","Partner","Partner","Direct"),
 entity=c("A","B","A","C","D","B","C"),value=c(1+2^-52,4,8,3,-2,-0,7))
# One partition, then ordinary charts. Each panel keeps its own scale.
build<-function(part)vi_selection(vi_bar(part,"month","value",group="channel",stack=TRUE,
 labels=FALSE,legend="bottom",x_label="Month",y_label="Supplied value",
 palette=c("#0f6f78","#e9a137")),"entity")
prepared<-vi_data_snapshot(d,list(source=list(id="Illustrative prepared regional results")))
parts<-vi_partition_series(prepared,"region",retain_groups=TRUE)
charts<-lapply(parts,build)
ids<-vapply(parts,function(p)as.character(p$metadata$partition$key$region[[1L]]),"")
board<-Display(stats::setNames(charts,ids),columns=3,height="440px",link="facet-entities")
args<-commandArgs(trailingOnly=TRUE)
if(length(args))vi_export(board,args[[1]],title="Comparable supplied regional panels") else board
