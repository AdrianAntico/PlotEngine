test_that("full live payload remains authoritative without duplicate admission", {
 prior<-VisualizationIntelligence:::.vi_trust_enabled()
 on.exit(vi_config(trust=prior),add=TRUE);vi_config(trust=TRUE)
 old<-function(x,transport) {
  option<-VisualizationIntelligence:::.vi_selection_option(vi_plot_option(x),x)
  payload<-VisualizationIntelligence:::.vi_chart_payload(x,option,transport)
  selection<-attr(option,"vi_selection_keys");attr(option,"vi_selection_keys")<-NULL
  admitted<-vi_chart(option,x$specification$controls)
  option<-admitted$option
  if(!is.null(payload))option<-VisualizationIntelligence:::vi_attach_payload(option,payload)
  option<-VisualizationIntelligence:::.vi_selection_dataset(option,selection)
  option<-VisualizationIntelligence:::.vi_aesthetic_dataset(option,x)
  list(option=option,controls=VisualizationIntelligence:::vi_controls_for_widget(admitted$controls))
 }
 for(n in 1:3) {
  d<-data.frame(id=c("A","B","C"),x=c("a","b","c"),y=c(-0,1+.Machine$double.eps,n/3))
  c<-vi_selection(Bars(d,"x","y",on_click=htmlwidgets::JS("function(p){return p.value;}")),"id")
  for(t in c("auto","rows","columns")) {
   now<-VisualizationIntelligence:::.vi_chart_message_payload(c,transport=t)
   expect_identical(VisualizationIntelligence:::.vi_live_wire(list(widget=now)),VisualizationIntelligence:::.vi_live_wire(list(widget=old(c,t))))
  }
 }
 vi_config(trust=FALSE)
 session<-new.env();session$input<-list();session$ns<-identity;sent<-0L
 session$sendCustomMessage<-function(type,message){sent<<-sent+1L}
 good<-Bars(data.frame(x="a",y=1),"x","y");p<-vi_proxy("plot",session,good)
 bad<-good;bad$specification$controls$on$click<-htmlwidgets::JS("function(){return 847;} ")
 expect_error(vi_update(p,chart=bad),"VI_CALLBACK")
 expect_identical(sent,0L);expect_equal(p$sequence,0)
 bad<-good;bad$prepared$data$y<-Inf
 expect_error(vi_update(p,chart=bad),"cannot be JSON")
 expect_identical(sent,0L)
})


test_that("literal registered-theme reuse cannot confer callback admission", {
 prior<-VisualizationIntelligence:::.vi_trust_enabled()
 on.exit(vi_config(trust=prior),add=TRUE)
 vi_config(trust=TRUE)
 theme<-list(name="closure6-pure",theme=list(backgroundColor="#123456",textStyle=list(fontSize=12)))
 wire<-function(t)VisualizationIntelligence:::.vi_live_wire(list(widget=list(controls=list(registerTheme=t))))
 original<-wire(theme);expect_identical(wire(theme),original)
 changed<-theme;changed$theme$textStyle$fontSize<-14
 expect_false(identical(wire(changed),original))
 script<-theme;script$theme$tooltip<-list(formatter=htmlwidgets::JS("function(){return 1;}"))
 wire(script)
 vi_config(trust=FALSE)
 expect_error(wire(script),"VI_CALLBACK")
 # Re-prime the literal slot, then change a leaf or insert a script.
 expect_identical(wire(theme),original)
 script2<-theme;script2$theme$tooltip<-list(formatter=htmlwidgets::JS("function(){return 2;}"))
 expect_error(wire(script2),"VI_CALLBACK")
 bad<-theme;bad$theme$textStyle$fontSize<-Inf
 expect_error(wire(bad),"cannot be JSON")
 expect_identical(wire(theme),original)
})


test_that("literal theme snapshots are isolated from by-reference attribute edits", {
 prior<-VisualizationIntelligence:::.vi_trust_enabled();on.exit(vi_config(trust=prior),add=TRUE)
 vi_config(trust=FALSE)
 theme<-list(name="closure6-byref",theme=list(tooltip=list(formatter="function(){return 847;}")))
 wire<-function(t)VisualizationIntelligence:::.vi_live_wire(list(widget=list(controls=list(registerTheme=t))))
 original<-wire(theme)
 data.table::setattr(theme$theme$tooltip$formatter,"class","JS_EVAL")
 expect_error(wire(theme),"VI_CALLBACK")
 restored<-list(name="closure6-byref",theme=list(tooltip=list(formatter="function(){return 847;}")))
 expect_identical(wire(restored),original)
})
