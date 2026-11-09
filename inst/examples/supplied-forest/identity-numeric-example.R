# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
d<-data.table(id=c(1,1+2^-52),label=c("Same supplied label","Same supplied label"),estimate=c(-0,.5),lower=c(-.1,.3),upper=c(.1,.7))
number<-vi_forest(d,"label","estimate","lower","upper",id="id",kind="supplied interval",level=.9,xlim=c(-.2,.8),title="Exact numeric identities")
s<-copy(d);s$id<-c("left<script>","right&side")
strings<-vi_forest(s,"label","estimate","lower","upper",id="id",title="Literal string identities")
vi_export(vi_board(list(number,strings),columns=1),commandArgs(trailingOnly=TRUE)[1],title="Forest identity controls")
