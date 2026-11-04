# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("theme changes reset generated title glow and preserve native effects", {
 d<-data.frame(x=c(1,2),y=c(-0,1.0000000000000002))
 c<-.pe_family_engines$Lines(data=d,x="x",y="y",title="Supplied signal",theme="aurora")
 before<-vi_plot_option(c)
 for(n in c("studio","nocturne","editorial","aurora","copper","ink")) {
  q<-vi_customize(c,theme=n);o<-vi_plot_option(q)
  expect_equal(o$title$textStyle$textShadowBlur,vi_design_inspect(vi_designs(),n)$native$title$textStyle$textShadowBlur)
  p<-tempfile(fileext=".rds");vi_save(q,p);r<-vi_open(p)
  expect_identical(vi_plot_option(r)$title,o$title)
  expect_equal(vi_plot_option(vi_customize(r,theme="aurora"))$title$textStyle$textShadowBlur,vi_design_inspect(vi_designs(),"aurora")$native$title$textStyle$textShadowBlur)
  expect_identical(o$dataset$source,before$dataset$source)
 }
 expect_identical(vi_plot_option(c),before)
 effect<-list(textShadowBlur=6,textShadowColor="#f0aabb",textShadowOffsetX=2,textShadowOffsetY=3)
 explicit<-.pe_family_engines$Lines(data=d,x="x",y="y",theme="aurora",native=list(title=list(textStyle=effect)))
 q<-vi_customize(explicit,theme="copper")
 for(k in names(effect))expect_identical(vi_plot_option(q)$title$textStyle[[k]],effect[[k]])
})
