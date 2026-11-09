test_that("no-argument discovery guides an actual first-use request", {
 g<-vi_discover()
 expect_identical(g$mode,"start")
 expect_identical(g$discover[["function"]],"vi_discover")
 expect_true(length(g$examples)>0L)
 expect_error(vi_discover(NULL,roles="x"),"explicit intent")
 expect_error(vi_discover(""),"intent")
 expect_error(vi_discover(compact=NA),"compact")
})
test_that("declared intents recover observed natural tasks without data inference", {
 a<-vi_discover("compare quarterly actual planned amounts",compact=TRUE,executable=TRUE,input_kind="table")[[1]]
 expect_identical(a$id,"echarts.bar")
 # The preserved catalog can name a historical spec compiler route. It is
 # deliberately not advertised as a callable public function after migration.
 if(!a$constructors[[1]]$name%in%getNamespaceExports("PlotEngine"))expect_length(a$constructors[[1]]$argument_names,0L)
 expect_true("TitleParams"%in%unlist(.vi_discovery_arguments("Bars")))
 expect_false("TitleStyle"%in%unlist(.vi_discovery_arguments("Bars")))
 expect_false("height"%in%unlist(a$constructors[[1]]$argument_names))
 s<-vi_discover("supplied state vectors and positions",compact=TRUE,executable=TRUE,input_kind="table")[[1]]
 expect_identical(s$id,"analytical.phase_space")
 expect_identical(s$workflow$frames$data_ref,"states")
 expect_match(s$workflow$frame_selection,"vi_frame_index",fixed=TRUE)
 e<-vi_discover("ranking package returns point order best probabilities expected ranks pair comparisons copula intervals",compact=TRUE,executable=TRUE)[[1]]
 expect_identical(e$id,"experience.ranking")
 expect_identical(e$preparation[["function"]],"vi_experience_tables")
 expect_identical(names(e$preparation$required_returns),c("point","best","expected","pairs","copula"))
 expect_null(e$workflow$frames)
 expect_identical(e$constructors[[1]]$minimal_spec$children[[1]]$args$title,"Returned point scores and P(best)")
})
test_that("argument guidance is the actual public signature and caller-owned", {
 c<-vi_capability_catalog()
 for(r in c$capabilities)for(route in r$discovery$constructors){
  # Historical catalog routes remain preserved metadata, not public exports.
  # Removed vi_* routes must not be reintroduced to satisfy this assertion.
  if(!route$name%in%getNamespaceExports("PlotEngine")) {
   expect_length(PlotEngine:::.vi_discovery_arguments(route$name),0L)
  } else {
   expected<-as.list(setdiff(names(formals(getExportedValue("PlotEngine",route$name))),"..."))
   expect_identical(PlotEngine:::.vi_discovery_arguments(route$name),expected)
  }
 }
 a<-vi_discover();a$examples[[1]]<-"changed"
 expect_false(identical(vi_discover()$examples[[1]],"changed"))
})

test_that("unavailable discoveries do not offer a misleading construction recipe", {
 records<-vi_discover("forecast",include_unavailable=TRUE,compact=TRUE,limit=100)
 unavailable<-Filter(function(r)!length(r$constructors),records)
 expect_true(length(unavailable)>0L)
 expect_true(all(vapply(unavailable,function(r)identical(r$workflow$status,"not_executable"),logical(1))))
})

test_that("declared high-level role aliases filter without changing spec mappings", {
 a<-vi_discover("bar",roles=c("XVar","YVar"),compact=TRUE,executable=TRUE)
 b<-vi_discover("bar",roles=c("x","y"),compact=TRUE,executable=TRUE)
 expect_equal(Filter(function(x)x$id=="echarts.bar",a),Filter(function(x)x$id=="echarts.bar",b))
 route<-Filter(function(x)x$id=="echarts.bar",a)[[1]]$constructors[[1]]
 expect_equal(unlist(route$required_roles,use.names=FALSE),c("x","y"))
 expect_equal(names(route$minimal_spec$mapping),c("x","y"))
 expect_equal(route$role_aliases$x,list("XVar"))
 expect_length(vi_discover("bar",roles=c("quarter","actual"),executable=TRUE),0L)
})
test_that("frame guidance separates column roles from supplied constant meaning", {
 card<-vi_discover("vector field",compact=TRUE,executable=TRUE)[[1]]
 expect_match(card$workflow$frame_limits,"state_kind names an existing column",fixed=TRUE)
})
