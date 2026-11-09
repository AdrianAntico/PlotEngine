# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public VI. CSVs are illustrative display fixtures, not estimates.
library(PlotEngine)
args <- commandArgs(trailingOnly=TRUE)
out <- args[[1]]
here <- args[[2]]
dir.create(out, recursive=TRUE, showWarnings=FALSE)
d <- data.table::fread(file.path(here, 'signals.csv'))
b <- data.table::fread(file.path(here, 'categories.csv'))
band <- data.table::fread(file.path(here, 'band.csv'))
falls <- data.table::fread(file.path(here, 'waterfall.csv'))
ranges <- data.table::fread(file.path(here, 'ranges.csv'))
scenarios <- data.table::fread(file.path(here, 'scenarios.csv'))
steady <- scenarios[scenario=='Steady']
shift <- scenarios[scenario=='Shift']
b_mark <- data.table::copy(b)
b_mark[, supplied_mark := a]
plots <- list(
 line_comparison=Lines(
    data=d,
    x='step',
    y=c('alpha', 'beta', 'gamma'),
    height=460,
    theme='nocturne',
    TitleParams=TitleParams(text='Supplied signals, missing gap intact')
 ),
 line_reference=Lines(
    data=d,
    x='step',
    y='alpha',
    layers=list(vi_layer(
        'reference',
        name='Supplied reference',
        line_type='dashed',
        color='#CC7A45'
    )),
    height=460,
    theme='editorial',
    TitleParams=TitleParams(text='A reference, not an estimated trend')
 ),
 line_event=Lines(
    data=d,
    x='step',
    y='alpha',
    height=460,
    theme='aurora',
    TitleParams=TitleParams(text='Literal event on a supplied coordinate'),
    native=list(series=list(list(markPoint=list(symbol='pin',symbolSize=45,label=list(formatter='A'),data=list(list(name='Illustrative event A',coord=list(d$step[[31]],d$alpha[[31]])))))))
 ),
 line_step=Lines(
    data=b,
    x='order',
    y='state',
    height=460,
    theme='copper',
    TitleParams=TitleParams(text='Declared discrete states'),
    native=list(series=list(list(step='end')))
 ),
 line_navigation=Lines(
    data=d,
    x='step',
    y='beta',
    height=460,
    theme='studio',
    TitleParams=TitleParams(text='Explore supplied observations'),
    zoom=TRUE
 ),
 line_mixed=Lines(
    data=d,
    x='step',
    y='alpha',
    layers=list(vi_layer(
        'beta',
        type='bar',
        name='Supplied beta',
        opacity=.45
    )),
    height=460,
    theme='ink',
    zoom=FALSE,
    TitleParams=TitleParams(text='Line and bars, one supplied table')
 ),
 line_axes=vi_line(
    d,
    'step',
    'alpha',
    layers=list(vi_layer('net', 'bar', axis='right', name='Supplied net')),
    y_label='Alpha',
    secondary_label='Net',
    theme='midnight',
    zoom=FALSE,
    title='Two supplied measures, two axes'
 ),
 line_band=Areas(
    data=band,
    x='step',
    y=c('lower_edge','band_width'),
    SeriesParams=SeriesParams(stack='total'),
    show_symbol=FALSE,
    height=460,
    theme='aurora',
    TitleParams=TitleParams(text='Supplied lower edge and supplied width'),
    layers=list(vi_layer('estimate', type='line', name='Supplied estimate', line_width=2.5, color='#1D4E89')),
    native=list(
        series=list(
            list(showSymbol=FALSE, lineStyle=list(opacity=0), areaStyle=list(color='transparent'), itemStyle=list(color='transparent')),
            list(showSymbol=FALSE, areaStyle=list(opacity=.35)),
            list(lineStyle=list(width=2.5))
        ),
        legend=list(data=list('Supplied estimate'))
    )
 ),
 bar_ranked=Bars(
    data=b,
    x='category',
    y='a',
    orientation='horizontal',
    height=460,
    theme='nocturne',
    TitleParams=TitleParams(text='Caller-supplied order'),
    native=list(yAxis=list(inverse=TRUE))
 ),
 bar_grouped=Bars(
    data=b,
    x='category',
    y=c('a','b'),
    height=460,
    theme='editorial',
    TitleParams=TitleParams(text='Two supplied components')
 ),
 bar_stacked=Bars(
    data=b,
    x='category',
    y=c('a','b'),
    SeriesParams=SeriesParams(stack='total'),
    height=460,
    theme='aurora',
    TitleParams=TitleParams(text='Complete supplied components')
 ),
 bar_diverging=Bars(
    data=b,
    x='category',
    y='change',
    height=460,
    theme='copper',
    TitleParams=TitleParams(text='Supplied signed values'),
    native=list(series=list(list(markLine=list(silent=TRUE,symbol='none',data=list(list(yAxis=0,name='Zero'))))))
 ),
 bar_marker=Bars(
    data=b,
    x='category',
    y='a',
    layers=list(vi_layer(
        'goal',
        type='scatter',
        name='Supplied reference',
        symbol_size=12,
        color='#D35B65'
    )),
    height=460,
    theme='studio',
    TitleParams=TitleParams(text='Columns and supplied reference marks')
 ),
 bar_progress=Bars(
    data=b,
    x='category',
    y='progress',
    orientation='horizontal',
    x_min=0,
    x_max=100,
    height=460,
    theme='ink',
    TitleParams=TitleParams(text='Supplied percentages, explicit domain'),
    native=list(
        series=list(list(showBackground=TRUE, backgroundStyle=list(color='rgba(148,163,184,0.28)'), barWidth=14)),
        yAxis=list(inverse=TRUE)
    )
 ),
 bar_waterfall=Bars(
    data=falls,
    x='step',
    y=c('anchor','gain','drop','total'),
    SeriesParams=SeriesParams(stack='total'),
    labels=FALSE,
    height=460,
    theme='editorial',
    TitleParams=TitleParams(text='Supplied waterfall geometry'),
    native=list(
        series=list(
            list(itemStyle=list(color='transparent'), emphasis=list(disabled=TRUE)),
            list(itemStyle=list(color='#2A9D8F')),
            list(itemStyle=list(color='#E07A5F')),
            list(itemStyle=list(color='#1D4E89'))
        ),
        legend=list(data=list('gain','drop','total'))
    )
 ),
 bar_lollipop=Bars(
    data=b_mark,
    x='category',
    y='a',
    orientation='horizontal',
    labels=FALSE,
    height=460,
    theme='studio',
    TitleParams=TitleParams(text='Supplied value, stem from the baseline'),
    native=list(series=list(list(barWidth=4), list(symbolSize=14)), yAxis=list(inverse=TRUE)),
    layers=list(vi_layer('supplied_mark', type='scatter', name='Supplied value', symbol_size=14, color='#1D4E89'))
 ),
 bar_range=Bars(
    data=ranges,
    x='category',
    y=c('origin','reach'),
    SeriesParams=SeriesParams(stack='total'),
    orientation='horizontal',
    labels=FALSE,
    height=460,
    theme='nocturne',
    TitleParams=TitleParams(text='Supplied origin, reach, and end'),
    native=list(
        series=list(
            list(itemStyle=list(color='transparent'), emphasis=list(disabled=TRUE), barWidth=3),
            list(itemStyle=list(color='#7EB6D9'), barWidth=3),
            list(symbolSize=14)
        ),
        yAxis=list(inverse=TRUE),
        legend=list(show=FALSE)
    ),
    layers=list(
        vi_layer('end', type='scatter', name='Supplied end', symbol_size=14, color='#E7F6FF')
    )
 ))
spark <- function(column, title) Areas(
 data=d, x='step', y=column, theme='nocturne', height=150, TitleParams=TitleParams(text=title),
 show_symbol=FALSE, area_gradient=TRUE, zoom=FALSE,
 native=list(xAxis=list(show=FALSE), yAxis=list(show=FALSE), legend=list(show=FALSE), toolbox=list(show=FALSE), grid=list(top=36, right=12, bottom=12, left=12))
)
panel <- function(column) Lines(
 data=d, x='step', y=column, theme='editorial', y_min=0, y_max=90, height=280, TitleParams=TitleParams(text=column), show_symbol=FALSE,
 zoom=FALSE, native=list(series=list(list(triggerLineEvent=TRUE)))
)
plots$line_sparks <- Display(spark('alpha','Alpha'), spark('beta','Beta'), spark('gamma','Gamma'), columns=3, height=150)
plots$line_multiples <- Display(
 vi_selection(panel('alpha'), keys='step'),
 vi_selection(panel('beta'), keys='step'),
 vi_selection(panel('gamma'), keys='step'),
 columns=3, height=280, link='supplied-step', link_mode='selection'
)
plots$line_scenarios <- Evolution(
 scenarios, XVar='step', YVar='state', time='edition', keys='step', scenario='scenario',
 type='line', design='copper', title='Declared steps by supplied scenario',
 native=list(series=list(list(step='end')))
)
plots$bar_scenarios <- Display(
 vi_selection(Bars(data=steady, x='step', y='amount', theme='nocturne', TitleParams=TitleParams(text='Steady amounts'), height=320), keys='step'),
 vi_selection(Bars(data=shift, x='step', y='amount', theme='nocturne', TitleParams=TitleParams(text='Shift amounts'), height=320), keys='step'),
 columns=2, height=320, link='scenario-step', link_mode='selection'
)
for(name in names(plots)) {
 p<-plots[[name]]
 path<-file.path(out,paste0(name,'.rds'))
 vi_save(p,path)
 q<-vi_open(path)
 if(!is.null(p$prepared$data)) {
  stopifnot(isTRUE(all.equal(vi_plot_option(p),vi_plot_option(q),tolerance=0)))
  stopifnot(identical(lapply(p$prepared$data,serialize,NULL),lapply(q$prepared$data,serialize,NULL)))
 }
 vi_save(q,file.path(out,paste0(name,'.html')))
}
cat('Public R create/save/reopen/export workflows; supplied columns exact\n')
