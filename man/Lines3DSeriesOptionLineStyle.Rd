\name{Lines3DSeriesOptionLineStyle}
\alias{Lines3DSeriesOptionLineStyle}
\title{Lines3DSeriesOptionLineStyle native ECharts configuration}
\description{Typed configuration for Lines3DSeriesOption.lineStyle. Omission inherits existing values; explicit NULL clears a value.}
\usage{Lines3DSeriesOptionLineStyle(`color` = .pe_missing, `opacity` = .pe_missing, `width` = .pe_missing)}
\arguments{
\item{color}{The color of the line. Color is taken from [option.color Palette](../option-gl.md#color) by default.

In addition to color strings, RGBA values represented by arrays are supported, for example:

```
// pure white
[1, 1, 1, 1]
```

When using an array representation, each channel can set a value greater than 1 to represent the color value of HDR. Native path: color. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{opacity}{The opacity of the line. Native path: opacity. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{width}{The width of the line. Native path: width. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
