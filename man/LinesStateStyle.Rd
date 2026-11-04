\name{LinesStateStyle}
\alias{LinesStateStyle}
\title{LinesStateStyle native ECharts configuration}
\description{Typed configuration for LinesStateOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{LinesStateStyle(`label` = .pe_missing, `lineStyle` = .pe_missing)}
\arguments{
\item{label}{Controls the native label setting of LinesStateOption. Native path: label. Native declaration: SeriesLineLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of LinesStateOption. Native path: lineStyle. Native declaration: LinesLineStyleOption<(TCbParams extends never ? never : (params: TCbParams) => ZRColor) | ZRColor>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
