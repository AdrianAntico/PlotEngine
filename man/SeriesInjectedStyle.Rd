\name{SeriesInjectedStyle}
\alias{SeriesInjectedStyle}
\title{SeriesInjectedStyle native ECharts configuration}
\description{Typed configuration for SeriesInjectedOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{SeriesInjectedStyle(`markArea` = .pe_missing, `markLine` = .pe_missing, `markPoint` = .pe_missing, `tooltip` = .pe_missing)}
\arguments{
\item{markArea}{Controls the native mark area setting of SeriesInjectedOption. Native path: markArea. Native declaration: MarkAreaOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{markLine}{Controls the native mark line setting of SeriesInjectedOption. Native path: markLine. Native declaration: MarkLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{markPoint}{Controls the native mark point setting of SeriesInjectedOption. Native path: markPoint. Native declaration: MarkPointOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{tooltip}{Controls the native tooltip setting of SeriesInjectedOption. Native path: tooltip. Native declaration: SeriesTooltipOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
