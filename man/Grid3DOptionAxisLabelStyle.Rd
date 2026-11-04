\name{Grid3DOptionAxisLabelStyle}
\alias{Grid3DOptionAxisLabelStyle}
\title{Grid3DOptionAxisLabelStyle native ECharts configuration}
\description{Typed configuration for Grid3DOption.axisLabel. Omission inherits existing values; explicit NULL clears a value.}
\usage{Grid3DOptionAxisLabelStyle(`inside` = .pe_missing, `interval` = .pe_missing, `margin` = .pe_missing, `rotate` = .pe_missing, `show` = .pe_missing, `textStyle` = .pe_missing)}
\arguments{
\item{inside}{Controls the native inside setting of Grid3DOption.axisLabel. Native path: inside. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{interval}{axis scale label is valid in the category axis.

By default, `interval` is automatically calculated to ensure a good display.

It can be set to 0 to force all labels to be displayed.

If the value is `1`, it means "displays a label every other label". If the value is `2`, it means "displays a label between two labels", and so on.

The interval data can be represented by a numerical value or by a callback function. The format of the callback function is as follows:

```
(index:number, value: string) => boolean
```

The first parameter is the index of the class, the second value is the name of the class, and if it is skipped, it returns `false`. Native path: interval. Native declaration: number|Function. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{margin}{The margin between the axis label and the axis line.

**Note：** This distance is three-dimensional space, not screen space. Native path: margin. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{rotate}{Controls the native rotate setting of Grid3DOption.axisLabel. Native path: rotate. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Set this to be `false` to prevent the axis label from appearing. Native path: show. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{textStyle}{Controls the native text style setting of Grid3DOption.axisLabel. Native path: textStyle. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
