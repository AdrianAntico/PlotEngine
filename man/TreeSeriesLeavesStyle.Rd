\name{TreeSeriesLeavesStyle}
\alias{TreeSeriesLeavesStyle}
\title{TreeSeriesLeavesStyle native ECharts configuration}
\description{Typed configuration for TreeSeriesLeavesOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{TreeSeriesLeavesStyle(`blur` = .pe_missing, `emphasis` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing, `select` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (TreeSeriesStateOption) & ((TreeStatesMixin)['blur']). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (TreeSeriesStateOption) & (\{
        focus?: DefaultEmphasisFocus | 'ancestor' | 'descendant' | 'relative';
        scale?: boolean;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of TreeSeriesLeavesOption. Native path: itemStyle. Native declaration: ItemStyleOption<(never)>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of TreeSeriesLeavesOption. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Line style of the edge between node and it's parent. Native path: lineStyle. Native declaration: CurveLineStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (TreeSeriesStateOption) & ((TreeStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
