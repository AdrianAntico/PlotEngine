\name{SplitAreaStyle}
\alias{SplitAreaStyle}
\title{SplitAreaStyle native ECharts configuration}
\description{Typed configuration for SplitAreaOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{SplitAreaStyle(`areaStyle` = .pe_missing, `interval` = .pe_missing, `show` = .pe_missing)}
\arguments{
\item{areaStyle}{Controls the native area style setting of SplitAreaOption. Native path: areaStyle. Native declaration: AreaStyleOption<ZRColor[]>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{interval}{Controls the native interval setting of SplitAreaOption. Native path: interval. Native declaration: CategoryTickLabelSplitIntervalOption. Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Controls the native show setting of SplitAreaOption. Native path: show. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
