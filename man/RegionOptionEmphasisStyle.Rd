\name{RegionOptionEmphasisStyle}
\alias{RegionOptionEmphasisStyle}
\title{RegionOptionEmphasisStyle native ECharts configuration}
\description{Typed configuration for RegionOption.emphasis. Omission inherits existing values; explicit NULL clears a value.}
\usage{RegionOptionEmphasisStyle(`blurScope` = .pe_missing, `disabled` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing)}
\arguments{
\item{blurScope}{Controls the native blur scope setting of RegionOption.emphasis. Native path: blurScope. Native declaration: BlurScope. Literal alternatives: \{"string": ["coordinateSystem", "series", "global"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{disabled}{Controls the native disabled setting of RegionOption.emphasis. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of RegionOption.emphasis. Native path: itemStyle. Native declaration: GeoItemStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of RegionOption.emphasis. Native path: label. Native declaration: GeoLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
