\name{Map3DSeriesOptionDataEmphasisItemStyle}
\alias{Map3DSeriesOptionDataEmphasisItemStyle}
\title{Map3DSeriesOptionDataEmphasisItemStyle native ECharts configuration}
\description{Typed configuration for Map3DSeriesOption.data.emphasis.itemStyle. Omission inherits existing values; explicit NULL clears a value.}
\usage{Map3DSeriesOptionDataEmphasisItemStyle(`borderColor` = .pe_missing, `borderWidth` = .pe_missing, `color` = .pe_missing, `opacity` = .pe_missing)}
\arguments{
\item{borderColor}{The color of the border. Native path: borderColor. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{borderWidth}{The width of the border. With the border, you can distinguish each area more clearly. As shown below:

![](../../documents/asset/gl/img/geo-border.png) Native path: borderWidth. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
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
