\name{Polygons3DSeriesOptionItemStyle}
\alias{Polygons3DSeriesOptionItemStyle}
\title{Polygons3DSeriesOptionItemStyle native ECharts configuration}
\description{Typed configuration for Polygons3DSeriesOption.itemStyle. Omission inherits existing values; explicit NULL clears a value.}
\usage{Polygons3DSeriesOptionItemStyle(`borderColor` = .pe_missing, `borderWidth` = .pe_missing, `color` = .pe_missing, `opacity` = .pe_missing)}
\arguments{
\item{borderColor}{Controls the native border color setting of Polygons3DSeriesOption.itemStyle. Native path: borderColor. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{borderWidth}{Controls the native border width setting of Polygons3DSeriesOption.itemStyle. Native path: borderWidth. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{color}{The color of the graphic.

```
// pure white
[1, 1, 1, 1]
```

When using an array representation, each channel can set a value greater than 1 to represent the color value of HDR. Native path: color. Native declaration: string|Function. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{opacity}{The opacity of the graphic. Native path: opacity. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
