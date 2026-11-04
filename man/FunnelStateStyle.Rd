\name{FunnelStateStyle}
\alias{FunnelStateStyle}
\title{FunnelStateStyle native ECharts configuration}
\description{Typed configuration for FunnelStateOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{FunnelStateStyle(`itemStyle` = .pe_missing, `label` = .pe_missing, `labelLine` = .pe_missing)}
\arguments{
\item{itemStyle}{Controls the native item style setting of FunnelStateOption. Native path: itemStyle. Native declaration: ItemStyleOption<TCbParams>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of FunnelStateOption. Native path: label. Native declaration: FunnelLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{labelLine}{Controls the native label line setting of FunnelStateOption. Native path: labelLine. Native declaration: LabelLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
