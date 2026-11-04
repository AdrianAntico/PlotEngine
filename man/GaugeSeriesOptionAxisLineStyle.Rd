\name{GaugeSeriesOptionAxisLineStyle}
\alias{GaugeSeriesOptionAxisLineStyle}
\title{GaugeSeriesOptionAxisLineStyle native ECharts configuration}
\description{Typed configuration for GaugeSeriesOption.axisLine. Omission inherits existing values; explicit NULL clears a value.}
\usage{GaugeSeriesOptionAxisLineStyle(`lineStyle` = .pe_missing, `roundCap` = .pe_missing, `show` = .pe_missing)}
\arguments{
\item{lineStyle}{Controls the native line style setting of GaugeSeriesOption.axisLine. Native path: lineStyle. Native declaration: (Omit<LineStyleOption, 'color'>) & (\{
            color?: GaugeColorStop[];
        \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{roundCap}{Controls the native round cap setting of GaugeSeriesOption.axisLine. Native path: roundCap. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Controls the native show setting of GaugeSeriesOption.axisLine. Native path: show. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
