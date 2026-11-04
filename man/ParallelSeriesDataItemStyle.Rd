\name{ParallelSeriesDataItemStyle}
\alias{ParallelSeriesDataItemStyle}
\title{ParallelSeriesDataItemStyle native ECharts configuration}
\description{Typed configuration for ParallelSeriesDataItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{ParallelSeriesDataItemStyle(`blur` = .pe_missing, `emphasis` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing, `select` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (ParallelStateOption) & ((ParallelStatesMixin)['blur']). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (ParallelStateOption) & (DefaultStatesMixinEmphasis) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of ParallelSeriesDataItemOption. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of ParallelSeriesDataItemOption. Native path: lineStyle. Native declaration: LineStyleOption<((never) extends never ? never : (params: (never)) => ZRColor) | ZRColor>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (ParallelStateOption) & ((ParallelStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of ParallelSeriesDataItemOption. Native path: value. Native declaration: ParallelSeriesDataValue. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
