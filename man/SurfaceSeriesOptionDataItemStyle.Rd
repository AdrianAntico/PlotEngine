\name{SurfaceSeriesOptionDataItemStyle}
\alias{SurfaceSeriesOptionDataItemStyle}
\title{SurfaceSeriesOptionDataItemStyle native ECharts configuration}
\description{Typed configuration for SurfaceSeriesOption.data.itemStyle. Omission inherits existing values; explicit NULL clears a value.}
\usage{SurfaceSeriesOptionDataItemStyle(`color` = .pe_missing, `opacity` = .pe_missing)}
\arguments{
\item{color}{The color of the graphic.

```
// pure white
[1, 1, 1, 1]
```

When using an array representation, each channel can set a value greater than 1 to represent the color value of HDR. Native path: color. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{opacity}{The opacity of the graphic. Native path: opacity. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
