# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Run with an installed PlotEngine package:
# Rscript scientific-geometry.R output-directory
# Fixtures are illustrative supplied exports, not estimates computed by VI.
library(PlotEngine)
library(data.table)
a <- commandArgs(trailingOnly=TRUE)
out <- if(length(a))a[1] else "scientific-geometry-output"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
fixtures <- system.file("examples","scientific-geometry",package="PlotEngine")
field <- fread(file.path(fixtures,"field.csv"))
trajectories <- fread(file.path(fixtures,"trajectories.csv"))
contours <- fread(file.path(fixtures,"contours.csv"))
flow <- vi_vector_field(field,"x","y","xend","yend",id="id",
  title="Supplied flow field and phase trajectories",x_label="State x (m)",y_label="State y (m)",
  xlim=c(-.2,3.2),ylim=c(-.2,2.3),metadata=list(source=list(id="illustrative upstream export"),
  meaning="Endpoints supplied by owner; observed A and simulated B remain distinct"))
# Existing native composition, preserving each supplied trajectory order/time.
for(key in unique(trajectories$path)) {
 d <- trajectories[path==key]
 flow$option$series[[length(flow$option$series)+1L]] <- list(id=key,name=key,type="line",
   symbol="circle",symbolSize=5,smooth=FALSE,lineStyle=list(width=2,type="dashed"),
   data=lapply(seq_len(nrow(d)),function(i)list(d$x[i],d$y[i])))
}
flow$metadata$trajectories <- as.data.frame(trajectories)
joint <- vi_contour_geometry(contours,"x","y","path","level",
  title="Supplied joint uncertainty: disconnected modes",x_label="Parameter alpha",y_label="Parameter beta",
  xlim=c(-2.5,2.6),ylim=c(-2.5,2.7),colors=c("#2563eb","#d97706"),
  metadata=list(source=list(id="illustrative supplied posterior boundary export"),
    uncertainty=list(meaning="Owner-labelled mass contours; no density or mass calculated by VI")))
for(name in c("flow","joint")) {
 chart <- get(name)
 # Generic vi_chart metadata is carried through the public renderer.
 widget <- vi_render(chart,width=1000,height=650,elementId=name)
 htmlwidgets::saveWidget(widget,file.path(out,paste0(name,".html")),selfcontained=FALSE)
 saveRDS(chart,file.path(out,paste0(name,".rds")))
 stopifnot(isTRUE(all.equal(chart,readRDS(file.path(out,paste0(name,".rds"))))))
}
