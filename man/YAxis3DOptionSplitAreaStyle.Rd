\name{YAxis3DOptionSplitAreaStyle}
\alias{YAxis3DOptionSplitAreaStyle}
\title{YAxis3DOptionSplitAreaStyle native ECharts configuration}
\description{Typed configuration for YAxis3DOption.splitArea. Omission inherits existing values; explicit NULL clears a value.}
\usage{YAxis3DOptionSplitAreaStyle(`areaStyle` = .pe_missing, `interval` = .pe_missing, `show` = .pe_missing)}
\arguments{
\item{areaStyle}{Split area style. Native path: areaStyle. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{interval}{Axis splitArea is valid in the category axis. Defaults to the same as [axisLabel.interval](../option-gl.md#.axisLabel.interval).

By default, `interval` is automatically calculated to ensure a good display.

It can be set to 0 to force all labels to be displayed.

If the value is `1`, it means "displays a label every other label". If the value is `2`, it means "displays a label between two labels", and so on.

The interval data can be represented by a numerical value or by a callback function. The format of the callback function is as follows:

```
(index:number, value: string) => boolean
```

The first parameter is the index of the class, the second value is the name of the class, and if it is skipped, it returns `false`. Native path: interval. Native declaration: number|Function. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Set this to be `true` to show the splitArea. Native path: show. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
