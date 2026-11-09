# Archived demonstration. Not current instructions. Current calls are Discover(), exported constructors, Update(), Display(), World(), Save(), Open(), and Export().
# Optional real-owner example. No owner package is a new VI dependency.
library(PlotEngine)
library(data.table)
if(!requireNamespace("ProbabilityEngine",quietly=TRUE)||!requireNamespace("MathematicalIntelligence",quietly=TRUE))
 stop("Install the two upstream packages explicitly; VI does not substitute their calculations")
choose <- function(intent,name) {
 routes<-unlist(lapply(vi_discover(intent,limit=20),`[[`,"constructors"),recursive=FALSE)
 Filter(function(x)identical(x$name,name),routes)[[1]]$minimal_spec
}
revision<-ProbabilityEngine::pe_revision("normal",0,1)
x<-c(-2,-1,0,1,2);density<-ProbabilityEngine::pe_pdf(revision,x)
stopifnot(is.numeric(density),length(density)==length(x))
d<-vi_prepare_distribution(data.table(x=x,y=density),"density",metadata=list(source=list(package="ProbabilityEngine",revision=revision),limitations="Owner supplied ordinate evaluations; not probability masses"))
s<-choose("supplied density","vi_distribution");density_chart<-vi_spec_render(s,list(supplied=d),render=FALSE)
solution<-MathematicalIntelligence::mathi_ode(function(t,y)c(y[2],-y[1]),c(1,0),c(0,.1,.4))
stopifnot(is.matrix(solution$payload$y),length(solution$payload$times)==nrow(solution$payload$y))
t<-data.table(time=solution$payload$times,value=solution$payload$y[,1])
s2<-choose("mathematical solution trajectory","vi_line")
s2$args$metadata<-list(source=list(package="MathematicalIntelligence"),limitations="Numerical IVP trajectory; scientific state meaning remains external")
trajectory_chart<-vi_spec_render(s2,list(supplied=t),render=FALSE)
stopifnot(identical(t$value,solution$payload$y[,1]),identical(d$data$y,density))
a<-commandArgs(trailingOnly=TRUE)
if(length(a)) {
 out<-a[1];if(dir.exists(out))stop("Choose a new output directory");dir.create(out,recursive=TRUE)
 vi_export(density_chart,file.path(out,"density"));vi_export(trajectory_chart,file.path(out,"trajectory"))
 packages<-c("ProbabilityEngine","MathematicalIntelligence")
 receipt<-list(runtime=R.version.string,packages=lapply(packages,function(n)list(name=n,version=as.character(packageVersion(n)),source_sha=NULL,source_identity="Installed package has no verified RemoteSha; no canonical-source execution credit")),density=list(x=x,y=density),trajectory=list(time=t$time,value=t$value))
 jsonlite::write_json(receipt,file.path(out,"owner-results.json"),pretty=TRUE,auto_unbox=TRUE,digits=17,null="null")
}
