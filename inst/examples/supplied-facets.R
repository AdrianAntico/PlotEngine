# Rscript supplied-facets.R NEW_EXPORT_DIRECTORY
library(VisualizationIntelligence);library(data.table)
d<-data.table(region=c("North","North","South","South","South","West","West"),
 month=c("Jan","Feb","Feb","Mar","Mar","Jan","Mar"),channel=c("Direct","Partner","Direct","Direct","Partner","Partner","Direct"),
 entity=c("A","B","A","C","D","B","C"),value=c(1+2^-52,4,8,3,-2,-0,7))
# One public call: typed partitions, consistent categories/colors and signed scales.
build<-function(part)vi_selection(vi_bar(part,"month","value",group="channel",stack=TRUE,
 labels=FALSE,legend="bottom",x_label="Month",y_label="Supplied value",
 palette=c("#0f6f78","#e9a137")),"entity")
facets<-vi_facet(build,by="region",data=d,columns=3,height="440px",link="facet-entities",
 metadata=list(source=list(id="Illustrative prepared regional results")))
# These are ordinary VI charts for consumer live updates, keyed by typed facet IDs:
charts<-facets$facets$charts
args<-commandArgs(trailingOnly=TRUE)
if(length(args))vi_export(facets,args[[1]],title="Comparable supplied regional panels") else facets
