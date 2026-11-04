\name{ZAxis3DOptionAxisPointerLabelStyle}
\alias{ZAxis3DOptionAxisPointerLabelStyle}
\title{ZAxis3DOptionAxisPointerLabelStyle native ECharts configuration}
\description{Typed configuration for ZAxis3DOption.axisPointer.label. Omission inherits existing values; explicit NULL clears a value.}
\usage{ZAxis3DOptionAxisPointerLabelStyle(`formatter` = .pe_missing, `margin` = .pe_missing, `show` = .pe_missing, `textStyle` = .pe_missing)}
\arguments{
\item{formatter}{The formatter of the label. . The first parameter to the function is the value of the current axis. The second parameter to the function is an array of values for all axes.

```
(value: number, valueAll: Array) => string
``` Native path: formatter. Native declaration: Function. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{margin}{Distance between label and axis. Like the scale label, this distance is a 3D space rather than a screen pixel. Native path: margin. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Whether to display the label of axisPointer. Value axes are displayed by default, while category axes are not. Native path: show. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{textStyle}{Controls the native text style setting of ZAxis3DOption.axisPointer.label. Native path: textStyle. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
