\name{SplitLineStyle}
\alias{SplitLineStyle}
\title{SplitLineStyle native ECharts configuration}
\description{Typed configuration for SplitLineOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{SplitLineStyle(`interval` = .pe_missing, `lineStyle` = .pe_missing, `show` = .pe_missing, `showMaxLine` = .pe_missing, `showMinLine` = .pe_missing)}
\arguments{
\item{interval}{Controls the native interval setting of SplitLineOption. Native path: interval. Native declaration: CategoryTickLabelSplitIntervalOption. Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of SplitLineOption. Native path: lineStyle. Native declaration: LineStyleOption<ZRColor | ZRColor[]>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Controls the native show setting of SplitLineOption. Native path: show. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{showMaxLine}{Controls the native show max line setting of SplitLineOption. Native path: showMaxLine. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{showMinLine}{Controls the native show min line setting of SplitLineOption. Native path: showMinLine. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
