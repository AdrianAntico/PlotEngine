\name{GeoOptionSelectStyle}
\alias{GeoOptionSelectStyle}
\title{GeoOptionSelectStyle native ECharts configuration}
\description{Typed configuration for GeoOption.select. Omission inherits existing values; explicit NULL clears a value.}
\usage{GeoOptionSelectStyle(`disabled` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing)}
\arguments{
\item{disabled}{Controls the native disabled setting of GeoOption.select. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of GeoOption.select. Native path: itemStyle. Native declaration: GeoItemStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of GeoOption.select. Native path: label. Native declaration: GeoLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
