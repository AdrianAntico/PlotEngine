# Archived demonstration. Not current instructions. Current calls are Discover(), exported constructors, Update(), Display(), World(), Save(), Open(), and Export().
# Rscript <installed>/examples/intent-discovery.R NEW_OUTPUT_DIRECTORY
# Discovery supplies specifications; the shared compiler supplies every chart.
library(PlotEngine)
library(data.table)
select_spec <- function(intent,constructor) {
  found <- vi_discover(intent,limit=20)
  routes <- unlist(lapply(found,`[[`,"constructors"),recursive=FALSE)
  selected <- Filter(function(x)identical(x$name,constructor),routes)
  if(!length(selected))stop("No declared constructor for this intent")
  selected[[1]]$minimal_spec
}
fixtures <- list(
 effects=data.table(term=c("Treatment A","Treatment B","Treatment C"),effect=c(.8,1.3,1.7),lower=c(.6,1.1,1.2),upper=c(1,1.6,2.1)),
 components=data.table(a=c(1,0,0,.2),b=c(0,1,0,.3),c=c(0,0,1,.5)),
 field=data.table(x=c(0,1,0,1),y=c(0,0,1,1),value=c(0,.25,.5,1)),
 vectors=data.table(x=c(0,1,0),y=c(0,0,1),xend=c(1,1,1),yend=c(0,1,1)),
 fan=data.table(time=c(0,2,9),estimate=c(10,13,12),lower=c(8,10,9),upper=c(12,16,15)),
 contours=data.table(x=c(0,1,1,0,0),y=c(0,0,1,1,0),path="boundary",level=.7))
requests <- list(
 effects=c("compare supplied effect intervals","vi_forest"),
 components=c("ternary proportions","vi_ternary"),
 field=c("response surface","vi_surface_views"),
 vectors=c("vector field","vi_vector_field"),
 fan=c("forecast uncertainty","vi_interval_fan"),
 contours=c("joint posterior","vi_contour_geometry"))
specs <- lapply(names(requests),function(n) {
 s<-select_spec(requests[[n]][1],requests[[n]][2]);s$data<-n;s
});names(specs)<-names(requests)
# Same shared specification is modified, not reconstructed into a second grammar.
specs$effects <- vi_spec_modify(specs$effects,args=list(title="Supplied effects: discovered and compiled"))
charts <- lapply(specs,vi_spec_render,data=fixtures,render=FALSE)
stopifnot(identical(fixtures$effects$effect,c(.8,1.3,1.7)),identical(fixtures$field$value,c(0,.25,.5,1)))
# Explicit external state table: no nearest state, inferred scenario or interpolation.
fixtures$states <- data.table(scenario="baseline",time=rep(c(0,3),each=4),id=rep(1:4,2),
 a=c(fixtures$components$a,.8,.1,.1,.3),b=c(fixtures$components$b,.1,.8,.1,.3),c=c(fixtures$components$c,.1,.1,.8,.4))
evolving <- select_spec("coordinated time navigation","vi_ternary")
evolving$data <- "components"
charts$evolution <- vi_spec_render(evolving,fixtures,render=FALSE)
comparison <- vi_spec("board",children=list(specs$effects,specs$contours),args=list(columns=2))
charts$comparison <- vi_spec_render(comparison,fixtures,render=FALSE)
a<-commandArgs(trailingOnly=TRUE)
if(length(a)) {
 out<-a[1];if(dir.exists(out))stop("Choose a new output directory")
 dir.create(out,recursive=TRUE)
 for(n in names(charts))vi_export(charts[[n]],file.path(out,n),title=paste("Discovered",n))
 jsonlite::write_json(specs,file.path(out,"specifications.json"),auto_unbox=TRUE,pretty=TRUE,null="null",digits=17)
 saveRDS(list(specs=specs,inputs=fixtures),file.path(out,"readback.rds"))
}
invisible(charts)
