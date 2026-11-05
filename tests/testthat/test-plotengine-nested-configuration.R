test_that('nested native objects use structural source compatibility', {
 expect_equal(.pe_native(title(textStyle=textStyle(fontSize=20)))$textStyle$fontSize,20)
 expect_equal(.pe_native(option(title=list(title(text='A'))))$title[[1]]$text,'A')
 expect_error(title(textStyle=textStyle(data='wrong object')),'unused argument|structurally compatible')
 expect_error(option(title=list(title(data='wrong object'))),'unused argument|structurally compatible')
 expect_equal(.pe_native(title(textStyle=textStyle(color='red')))$textStyle,list(color='red'))
})
