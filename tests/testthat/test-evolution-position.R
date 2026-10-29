position_spec <- function(x) {
 h<-getFromNamespace(".vi_evolution_hook","VisualizationIntelligence")(x)
 getFromNamespace(".vi_wire_read","VisualizationIntelligence")(x$jsHooks$render[[h]]$data$wire)$spec
}
position_fixture <- function() {
 d<-data.table::data.table(t=as.numeric(0:3),id="A",x=c(-0,1+2^-52,2,3),y=as.numeric(4:7))
 f<-vi_prepare_frames(d,frame="t",keys="id")
 list(data=d,player=vi_evolution(vi_scatter(d,"x","y"),f,index=3L))
}
test_that("replacement frame containers preserve supplied key instead of ordinal",{
 a<-position_fixture();before<-serialize(a$player,NULL);d<-a$data[t!=0];f<-vi_prepare_frames(d,frame="t",keys="id")
 result<-vi_evolution(a$player,f);s<-position_spec(result)
 expect_identical(s$index,2L);expect_identical(s$keys[[2]],position_spec(a$player)$keys[[3]])
 expect_identical(serialize(a$player,NULL),before)
 path<-tempfile(fileext=".rds");vi_save(result,path);expect_equal(vi_open(path),result,tolerance=0)
 explicit<-vi_evolution(a$player,f,index=3L);expect_identical(position_spec(explicit)$index,3L)
})
test_that("missing implicit typed state refuses but an explicit index chooses supplied state",{
 a<-position_fixture();f<-vi_prepare_frames(a$data[t!=2],frame="t",keys="id")
 expect_error(vi_evolution(a$player,f),"VI_UPDATE_POSITION")
 expect_s3_class(vi_evolution(a$player,f,index=1L),"visualizationintelligence")
 typed<-data.table::copy(a$data);typed$t<-as.integer(typed$t)
 expect_error(vi_evolution(a$player,vi_prepare_frames(typed,frame="t",keys="id")),"VI_UPDATE_POSITION")
})
test_that("raw replacements retain their declared registry including empty states",{
 a<-position_fixture();r<-vi_evolution(a$player,a$data[t!=2]);s<-position_spec(r)
 expect_identical(s$index,3L);expect_length(s$keys,4L)
 expect_identical(s$keys[[3]],position_spec(a$player)$keys[[3]])
})
test_that("reordered supplied registry and nested displays retain exact key and values",{
 a<-position_fixture();f<-vi_prepare_frames(a$data[4:1],frame="t",keys="id")
 r<-vi_evolution(a$player,f,frame_order="supplied");s<-position_spec(r)
 expect_identical(s$index,2L);expect_identical(s$keys[[2]],position_spec(a$player)$keys[[3]])
 w<-vi_tabs(list(a$player,a$player),titles=c("One","Two"));v<-vi_evolution(w,f)
 expect_identical(position_spec(v$widgets[[1]])$keys[[2]],s$keys[[2]])
 expect_identical(a$data$x[2],1+2^-52)
})
