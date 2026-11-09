partition_data <- function()data.table::data.table(x=rep(1:2,2),y=c(-0,1.0000000000000002,3,4),lab=rep(c('Lab X','Lab Y'),each=2))
test_that('partition grids own labels and preserve authored native titles', {
 d<-partition_data()
 for(f in c('Lines','Areas','Bars','Points')) {
  c<-do.call(get(f),list(data=d,x='x',y='y',group='lab',TitleParams=TitleParams(text='Summaries',subtext='Quarterly distribution'),DisplayParams=DisplayParams(type='grid')))
  expect_identical(c$partition_labels,c('Lab X','Lab Y'))
  for(i in 1:2){o<-PlotOption(c$panels[[i]]$chart);expect_identical(o$title$text,'Summaries');expect_identical(o$title$subtext,'Quarterly distribution');expect_identical(serialize(c$panels[[i]]$chart$prepared$data$y,NULL),serialize(d$y[((i-1)*2+1):(i*2)],NULL))}
  h<-paste(as.character(vi_board_html(c)),collapse='');expect_match(h,'vi-partition-header');expect_match(h,'aria-labelledby=')
  file<-tempfile(fileext='.rds');Save(c,file);o<-Open(file);expect_identical(o$partition_labels,c$partition_labels)
  u<-Update(o,view=1,TitleParams=TitleParams(text='Revised'));expect_identical(u$partition_labels,c$partition_labels);expect_identical(PlotOption(u$panels[[1]]$chart)$title$subtext,'Quarterly distribution')
  expect_identical(Update(u,columns=1)$partition_labels,c$partition_labels)
 }
})
test_that('Boxes groups are externally identified without native title mutation', {
 d<-data.table::data.table(label=c('a','b'),lower=c(1,2),q1=c(2,3),median=c(3,4),q3=c(4,5),upper=c(5,6),lab=c('Lab X','Lab Y'))
 c<-Boxes(d,label='label',lower='lower',q1='q1',median='median',q3='q3',upper='upper',group='lab',TitleParams=TitleParams(text='Summaries',subtext='Quarterly distribution'),DisplayParams=DisplayParams(type='grid'))
 expect_identical(c$partition_labels,c('Lab X','Lab Y'))
 for(p in c$panels){expect_identical(PlotOption(p$chart)$title$text,'Summaries');expect_identical(PlotOption(p$chart)$title$subtext,'Quarterly distribution')}
})
test_that('tabs and sections use only existing container labels', {
 for(mode in c('tabs','sections')) {
  c<-Areas(partition_data(),'x','y',group='lab',TitleParams=TitleParams(text='Keep',subtext='Also keep'),DisplayParams=DisplayParams(type=mode))
  expect_identical(c$titles,c('Lab X','Lab Y'))
  h<-paste(as.character(if(mode=='tabs')vi_tabs_html(c)else vi_sections_html(c)),collapse='');expect_false(grepl('class="vi-partition-header"',h,fixed=TRUE))
 }
 single<-Areas(partition_data(),'x','y',group='lab');expect_null(single$partition_labels)
 standalone<-Display(list(single,single));expect_null(standalone$partition_labels)
 sales<-data.table::data.table(month=c("Jan","Feb"),amount=c(1,2),plan=c(3,4))
 line<-Lines(sales,x="month",y="amount");bars<-Bars(sales,x="month",y="plan")
 headers<-Display(list(line,bars),columns=2,titles=c("Takings","Plan"))
 expect_identical(headers$partition_labels,c("Takings","Plan"))
 expect_identical(PlotOption(headers)[[1]]$title$text,PlotOption(line)$title$text)
 expect_true(grepl('class="vi-partition-header"',paste(as.character(vi_board_html(headers)),collapse=''),fixed=TRUE))
 both<-Display(list(Lines(sales,x="month",y="amount",TitleParams=TitleParams(text="Monthly takings")),Bars(sales,x="month",y="plan",TitleParams=TitleParams(text="Monthly plan"))),columns=2,titles=c("Counter","Target"))
 expect_identical(both$partition_labels,c("Counter","Target"))
 expect_identical(PlotOption(both)[[1]]$title$text,"Monthly takings")
 edited<-Update(both,view="Counter",TitleParams=TitleParams(text="Revised takings"))
 expect_identical(edited$partition_labels,c("Counter","Target"))
 expect_identical(PlotOption(edited)[[1]]$title$text,"Revised takings")
 expect_identical(PlotOption(edited)[[2]]$title$text,"Monthly plan")
 file<-tempfile(fileext=".rds");Save(headers,file);opened<-Open(file);expect_identical(opened$partition_labels,headers$partition_labels)
})
test_that('supported keys keep actual labels, order and missing distinctions', {
 for(v in list(c('NA','????','<script> &'),c(1,1.0000000000000002,2),as.Date('2026-01-01')+0:2,c(TRUE,FALSE,TRUE))) {
  d<-data.table::data.table(x=1:3,y=c(1,2,3),g=v);c<-Lines(d,'x','y',group='g',DisplayParams=DisplayParams(type='grid'))
  expect_null(names(c$partition_labels));expect_equal(length(c$partition_labels),data.table::uniqueN(v));expect_false(anyDuplicated(c$partition_labels)>0)
  for(i in seq_along(c$panels))expect_equal(data.table::uniqueN(c$panels[[i]]$chart$prepared$data$g),1)
 }
 d<-data.table::data.table(x=1:2,y=1:2,g=c('NA',NA_character_));expect_error(Lines(d,'x','y',group='g',DisplayParams=DisplayParams(type='grid')),'missing|INVALID_SERIES_KEY')
 d$g<-c('NA','NA missing literal');expect_identical(Lines(d,'x','y',group='g',DisplayParams=DisplayParams(type='grid'))$partition_labels,d$g)
})
