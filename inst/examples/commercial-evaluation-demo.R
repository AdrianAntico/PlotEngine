# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript commercial-evaluation-demo.R reference/results.json defaulting/results.json mutation/results.json NEW_EXPORT_DIRECTORY
# Receipts must be authorized public-demo results. No task inputs or answer keys are read.
library(PlotEngine)
invisible(vi_config(trust = TRUE))
library(data.table)
a<-commandArgs(trailingOnly=TRUE)
if(length(a)!=4L)stop("Supply three public-demo result JSON files and a new export directory")
receipts<-lapply(a[1:3],function(p)jsonlite::fromJSON(p,simplifyVector=FALSE))
if(any(!vapply(receipts,function(r)identical(r$split,"public_demo"),logical(1))))stop("This demonstration accepts the public-demo split only")
labels<-c("Reference implementation","Defaulting implementation","Input-mutating implementation")
statuses<-unique(c("PASS","FAIL","MUTATION","HUMAN_REQUIRED",unlist(lapply(receipts,function(r)vapply(r$results,`[[`,"","status")))))
counts<-rbindlist(lapply(seq_along(receipts),function(i){r<-receipts[[i]];n<-table(factor(vapply(r$results,`[[`,"","status"),levels=statuses));data.table(candidate=i,status=statuses,count=as.integer(n))}))
counts[,display:=fifelse(status=="PASS","Passed",fifelse(status=="FAIL","Incorrect",fifelse(status=="MUTATION","Input changed",fifelse(status=="HUMAN_REQUIRED","Human review",status))))]
frames<-vi_prepare_frames(counts,"candidate","status",metadata=list(source=list(id="Synthetic control receipts")))
chart<-vi_bar(vi_frame_data(frames,1),"display","count",label_by="count",tooltip_fields=c("status","count"),title="Observed evaluation outcomes",x_label="Case outcome",y_label="Cases",y_min=0,y_max=max(counts$count),legend="none",native=list(animation=FALSE))
nodes<-rbindlist(lapply(seq_along(receipts),function(i){s<-receipts[[i]]$summary;data.table(candidate=i,id=c("outputs","checks","objective","human","receipt"),label=c("Supplied\noutputs","Structure\nchecks",paste0("Objective\n",s$objective_pass," / ",s$objective_total),"Human\nreview","Evidence\nreceipt"),x=c(0,100,200,200,300),y=c(0,0,60,-60,0),width=70,height=40,group=c("flow","flow","review","review","flow"))}))
edges<-rbindlist(lapply(seq_along(receipts),function(i)data.table(candidate=i,id=c("input","objective","human","accept","review","retry"),from=c("outputs","checks","checks","objective","human","checks"),to=c("checks","objective","human","receipt","receipt","outputs"),meaning=c("validate","compare references","expert judgment","record","attribute","repair and retry"))))
edges[,display:=rep(c("validate","compare","review","record","attribute","retry"),length(receipts))]
nf<-vi_prepare_frames(nodes,"candidate","id");ef<-vi_prepare_frames(edges,"candidate","id")
process<-vi_process_structure(vi_prepare_relationship_frames(nf,ef,"from","to"),node_label="label",relationship_type="meaning",group="group",groups=data.frame(id=c("flow","review"),parent=c(NA,"flow"),label=c("Evaluation lifecycle","Review")))
scene<-vi_process_scene(process,layout="supplied",x="x",y="y",width="width",height="height",edge_label="display",x_range=c(-60,360),y_range=c(-140,140),title="Analytical evaluation flow",transition=FALSE,controls=vi_controls(on=list(vi_on("viselectionchanged",htmlwidgets::JS("function(p){window.viCommercialSelectionCount=(window.viCommercialSelectionCount||0)+1;}")))))
board<-vi_board(list(Process=vi_panel(vi_evolution(scene,process,labels=labels,playback_group="evaluation-demo",elementId="commercial-process"),height="520px"),Outcomes=vi_panel(vi_evolution(chart,frames,labels=labels,playback_group="evaluation-demo",elementId="commercial-outcomes"),height="520px")),columns=2)
receipt<-vi_export(board,a[4],title="Analytical evaluation pilot: synthetic demonstration")
cat(receipt$index,"\n")
