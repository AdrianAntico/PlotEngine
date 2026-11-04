\name{LinesDataItemOptionSelectStyle}
\alias{LinesDataItemOptionSelectStyle}
\title{LinesDataItemOptionSelectStyle native ECharts configuration}
\description{Typed configuration for LinesDataItemOption.select. Omission inherits existing values; explicit NULL clears a value.}
\usage{LinesDataItemOptionSelectStyle(`disabled` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing)}
\arguments{
\item{disabled}{Controls the native disabled setting of LinesDataItemOption.select. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of LinesDataItemOption.select. Native path: label. Native declaration: SeriesLineLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of LinesDataItemOption.select. Native path: lineStyle. Native declaration: LinesLineStyleOption<((never) extends never ? never : (params: (never)) => ZRColor) | ZRColor>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
