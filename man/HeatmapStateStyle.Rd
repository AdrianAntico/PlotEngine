\name{HeatmapStateStyle}
\alias{HeatmapStateStyle}
\title{HeatmapStateStyle native ECharts configuration}
\description{Typed configuration for HeatmapStateOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{HeatmapStateStyle(`itemStyle` = .pe_missing, `label` = .pe_missing)}
\arguments{
\item{itemStyle}{Controls the native item style setting of HeatmapStateOption. Native path: itemStyle. Native declaration: (ItemStyleOption<(never)>) & (\{
        borderRadius?: number | number[];
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of HeatmapStateOption. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
