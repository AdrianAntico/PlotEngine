test_that('nested native objects use structural source compatibility', {
 expect_equal(.pe_native(TitleStyle(textStyle=TextStyle(fontSize=20)))$textStyle$fontSize,20)
 expect_equal(.pe_native(EChartsStyle(title=list(TitleStyle(text='A'))))$title[[1]]$text,'A')
 expect_error(TitleStyle(textStyle=LegendStyle(data='wrong object')),'structurally compatible')
 expect_error(EChartsStyle(title=list(LegendStyle(data='wrong object'))),'structurally compatible')
 expect_equal(.pe_native(TitleStyle(textStyle=TextStyle(color='red')))$textStyle,list(color='red'))
})
