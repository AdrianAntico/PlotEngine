# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
posterior_fixture<-function(name)fread(system.file("examples","joint-posterior",paste0(name,".csv"),package="PlotEngine"))
posterior_views<-function(scenario="Reference") {
 selected<-scenario;b<-posterior_fixture("boundaries")[scenario==selected];p<-posterior_fixture("draws")[scenario==selected]
 m<-list(source=list(id="illustrative upstream joint posterior export"),scenario=scenario,state_kind="supplied simulation",
  limitations="Boundary vertices, draws and marginal ordinates are supplied independently. No contours, densities, probabilities, credible mass or containment computed by VI.")
 joint<-vi_contour_geometry(b,"alpha","beta","path","level",points=p,point_x="alpha",point_y="beta",point_id="draw_id",
  kind="Supplied credible boundary",title=paste("Supplied joint posterior /",scenario),x_label="alpha",y_label="beta",xlim=c(-1,3),ylim=c(-1,2.5),
  point_size=8,metadata=m,native=list(legend=list(top=46),grid=list(top=100)))
 marginal<-function(parameter) {
  chosen<-parameter;d<-posterior_fixture("marginals")[scenario==selected & parameter==chosen]
  vi_line(d,"coordinate","density",title=paste("Supplied marginal /",parameter),x_label=parameter,y_label="Supplied density ordinate",
    x_min=-1,x_max=if(parameter=="alpha")3 else 2.5,y_min=0,y_max=1,metadata=m)
 }
 list(joint=joint,alpha=marginal("alpha"),beta=marginal("beta"))
}
