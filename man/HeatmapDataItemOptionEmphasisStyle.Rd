\name{HeatmapDataItemOptionEmphasisStyle}
\alias{HeatmapDataItemOptionEmphasisStyle}
\title{HeatmapDataItemOptionEmphasisStyle native ECharts configuration}
\description{Typed configuration for HeatmapDataItemOption.emphasis. Omission inherits existing values; explicit NULL clears a value.}
\usage{HeatmapDataItemOptionEmphasisStyle(`blurScope` = .pe_missing, `disabled` = .pe_missing, `focus` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing)}
\arguments{
\item{blurScope}{Controls the native blur scope setting of HeatmapDataItemOption.emphasis. Native path: blurScope. Native declaration: BlurScope. Literal alternatives: \{"string": ["coordinateSystem", "series", "global"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{disabled}{Controls the native disabled setting of HeatmapDataItemOption.emphasis. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{focus}{Controls the native focus setting of HeatmapDataItemOption.emphasis. Native path: focus. Native declaration: DefaultEmphasisFocus. Literal alternatives: \{"string": ["none", "self", "series"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of HeatmapDataItemOption.emphasis. Native path: itemStyle. Native declaration: (ItemStyleOption<(never)>) & (\{
        borderRadius?: number | number[];
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of HeatmapDataItemOption.emphasis. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
