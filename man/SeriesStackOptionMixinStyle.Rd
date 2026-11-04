\name{SeriesStackOptionMixinStyle}
\alias{SeriesStackOptionMixinStyle}
\title{SeriesStackOptionMixinStyle native ECharts configuration}
\description{Typed configuration for SeriesStackOptionMixin. Omission inherits existing values; explicit NULL clears a value.}
\usage{SeriesStackOptionMixinStyle(`stack` = .pe_missing, `stackOrder` = .pe_missing, `stackStrategy` = .pe_missing)}
\arguments{
\item{stack}{Controls the native stack setting of SeriesStackOptionMixin. Native path: stack. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stackOrder}{Controls the native stack order setting of SeriesStackOptionMixin. Native path: stackOrder. Native declaration: ('seriesAsc') | ('seriesDesc'). Literal alternatives: \{"string": ["seriesAsc", "seriesDesc"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stackStrategy}{Controls the native stack strategy setting of SeriesStackOptionMixin. Native path: stackStrategy. Native declaration: ('samesign') | ('all') | ('positive') | ('negative'). Literal alternatives: \{"string": ["samesign", "all", "positive", "negative"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
