test_that('typed native header and grid intent outrank generated responsive branches', {
 d<-data.table::data.table(x=c('a','b'),y=c(-0,1.0000000000000002))
 base<-Bars(d,'x','y');before<-PlotOption(base)
 configured<-Bars(d,'x','y',TitleStyle=TitleStyle(textStyle=TitleTextStyle(width=144,overflow='truncate')),GridStyle=GridStyle(left=91,containLabel=TRUE,outerBoundsMode='none'))
 changed<-Update(base,TitleStyle=TitleStyle(textStyle=TitleTextStyle(width=144,overflow='truncate')),GridStyle=GridStyle(left=91,containLabel=TRUE,outerBoundsMode='none'))
 for(c in list(configured,changed)) {
  o<-PlotOption(c)
  root_title<-.vi_config_components(o$title)[[1L]]
  expect_identical(root_title$textStyle$width,144);expect_identical(root_title$textStyle$overflow,'truncate')
  for(m in o$media) {
   part<-.vi_config_components(m$option$title)
   title<-.vi_object_merge(root_title,if(length(part))part[[1L]] else list())
   root_grid<-.vi_config_components(o$grid)[[1L]];part<-.vi_config_components(m$option$grid)
   grid<-.vi_object_merge(root_grid,if(length(part))part[[1L]] else list())
   expect_identical(title$textStyle$width,144);expect_identical(title$textStyle$overflow,'truncate')
   expect_identical(grid$left,91);expect_true(grid$containLabel);expect_identical(grid$outerBoundsMode,'none')
  }
  expect_identical(o$dataset,before$dataset);expect_identical(c$prepared$data,base$prepared$data)
  f<-tempfile(fileext='.rds');Save(c,f);expect_equal(PlotOption(Open(f)),o)
 }
 expect_identical(PlotOption(base),before)
})


test_that('empty typed native configurations are objects and explicit arrays remain arrays', {
 empty<-.pe_native(TitleTextStyle())
 expect_identical(names(empty),character())
 expect_identical(as.character(jsonlite::toJSON(empty,auto_unbox=TRUE)),"{}")
 title<-.pe_native(TitleStyle(textStyle=TitleTextStyle()))
 expect_identical(as.character(jsonlite::toJSON(title,auto_unbox=TRUE)),"{\"textStyle\":{}}")
 rich<-.pe_native(TitleStyle(rich=list(note=TextCommonStyle())))
 expect_identical(as.character(jsonlite::toJSON(rich,auto_unbox=TRUE)),"{\"textStyle\":{\"rich\":{\"note\":{}}}}")
 expect_identical(.pe_native(TitleStyle(textStyle=NULL))$textStyle,NULL)
 expect_identical(as.character(jsonlite::toJSON(.pe_native(LineSeriesStyle(data=list())),auto_unbox=TRUE)),"{\"data\":[]}")
 expect_error(TitleStyle(textStyle=GridStyle(left=1)),'compatible|union')
})
