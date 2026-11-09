# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Public installed0.1.1 examples. All numbers below are supplied demonstration
# quantities, not estimates or qualified scientific findings. No random generator.
library(PlotEngine)
unit_records <- function(columns,unit) lapply(columns,function(n)list(ref=vi_ref(n),unit=unit))
style <- c(vi_theme_options("light",vi_palette("okabe_ito")),vi_toolbox_options(),list(animation=FALSE))
controls <- vi_controls(renderer="svg")
wide <- vi_prepare_data(data.frame(category=c("A","B"),first=c(6,-3),second=c(-2,4)),
 metadata=list(units=unit_records(c("first","second"),"USD"),source=list(id="supplied-demonstration"),currentness="unknown"))
grouped <- vi_bars(wide,"category",c("first","second"),title="Grouped supplied values",options=style,controls=controls)
stacked <- vi_bars(wide,"category",c("first","second"),stack=TRUE,title="Signed stacked values",options=style,controls=controls)
bins <- vi_prepare_distribution(data.frame(lower=c(0,1,4),upper=c(1,4,10),count=c(2,5,3),closure=c("[)","[)","[]")),"histogram",
 metadata=list(units=unit_records(c("lower","upper"),"mg"),source=list(id="supplied-bin-table"),currentness="unknown"))
histogram <- vi_distribution(bins,"histogram",title="Unequal-width supplied bins",options=style,controls=controls)
density_data <- vi_prepare_distribution(data.frame(x=c(0,1,2,3),y=c(.1,.4,.3,.1)),"density",
 metadata=list(method="supplied coordinates; no density fit",source=list(id="supplied-density"),currentness="unknown"))
density <- vi_distribution(density_data,"density",title="Supplied density coordinates",options=style,controls=controls)
qq_data <- vi_prepare_distribution(data.frame(position=c(.1,.3,.7,.9),theoretical=c(-2,-1,1,2),observed=c(-3,-.5,1.5,3)),"qq",
 metadata=list(reference="supplied theoretical quantiles",source=list(id="supplied-quantiles"),currentness="unknown"))
qq <- vi_distribution(qq_data,"qq",title="Supplied QQ coordinates",options=style,controls=controls)
interval_data <- vi_prepare_data(data.frame(x=c(1,2,3,4),estimate=c(3,4,5,6),lower=c(-2,NA,0,2),upper=c(1,NA,2,3)),
 metadata=list(units=unit_records(c("estimate","lower","upper"),"USD"),
  uncertainty=list(list(id="supplied-prediction",target=vi_ref("estimate"),lower=vi_ref("lower"),upper=vi_ref("upper"),kind="prediction",level=.8)),
  source=list(id="supplied-interval-demonstration"),currentness="unknown"))
band <- vi_uncertainty(interval_data,"x","estimate","supplied-prediction",connect=TRUE,
 title="Supplied interval with an interior gap",options=style,controls=controls)
roc_data <- vi_prepare_data(data.frame(fpr=c(0,.1,.4,1),tpr=c(0,.5,.9,1)),
 metadata=list(source=list(id="supplied-ROC-coordinates"),currentness="unknown",positive_class="explicit supplied class"))
roc <- vi_diagnostic(roc_data,"fpr","tpr","roc",title="Supplied ROC coordinates",options=style,controls=controls)
examples <- list(grouped=grouped,stacked=stacked,histogram=histogram,density=density,qq=qq,band=band,roc=roc)
small_multiples <- vi_layout(examples[c("grouped","histogram","density","roc")],ncol=2,height=440)
# Inspect: examples$band$prepared$metadata
# Display: examples$band
# Save: vi_save(examples$band,"supplied-band.html")
# Full scientific R retention: saveRDS(examples$band,"supplied-band.rds")
