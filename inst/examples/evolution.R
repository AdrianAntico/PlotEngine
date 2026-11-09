# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
# Empty time2 is explicitly supplied, never inferred or filled with observations.
d <- data.frame(time=c(1L,1L,3L,3L),id=c("A","B","A","C"),value=c(2,4,6,8))
f <- vi_prepare_frames(d,"time","id",frame_registry=data.frame(time=1:3))
chart <- vi_selection(vi_bar(vi_frame_data(f,1),"id","value"),"id")
vi_evolution(chart,f,labels=c("Initial","Empty supplied state","Recovery"),interval=800)
# Different registry orders can share playback_group; matching uses supplied keys.
