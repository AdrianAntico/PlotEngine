\name{TreemapSeriesVisualStyle}
\alias{TreemapSeriesVisualStyle}
\title{TreemapSeriesVisualStyle native ECharts configuration}
\description{Typed configuration for TreemapSeriesVisualOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{TreemapSeriesVisualStyle(`childrenVisibleMin` = .pe_missing, `colorAlpha` = .pe_missing, `colorMappingBy` = .pe_missing, `colorSaturation` = .pe_missing, `visibleMin` = .pe_missing, `visualDimension` = .pe_missing, `visualMax` = .pe_missing, `visualMin` = .pe_missing)}
\arguments{
\item{childrenVisibleMin}{Children will not be shown when area size of a node is smaller than this value (unit: px square). Native path: childrenVisibleMin. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorAlpha}{Controls the native color alpha setting of TreemapSeriesVisualOption. Native path: colorAlpha. Native declaration: (number[]) | ('none'). Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorMappingBy}{@deprecated Use colorBy instead Native path: colorMappingBy. Native declaration: ('value') | ('index') | ('id'). Literal alternatives: \{"string": ["value", "index", "id"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorSaturation}{Controls the native color saturation setting of TreemapSeriesVisualOption. Native path: colorSaturation. Native declaration: (number[]) | ('none'). Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{visibleMin}{A node will not be shown when its area size is smaller than this value (unit: px square). Native path: visibleMin. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{visualDimension}{Which dimension will be applied with the visual properties. Native path: visualDimension. Native declaration: (number) | (string). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{visualMax}{Controls the native visual max setting of TreemapSeriesVisualOption. Native path: visualMax. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{visualMin}{Controls the native visual min setting of TreemapSeriesVisualOption. Native path: visualMin. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
