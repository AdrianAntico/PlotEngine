\name{YAxis3DOptionAxisLabelTextStyle}
\alias{YAxis3DOptionAxisLabelTextStyle}
\title{YAxis3DOptionAxisLabelTextStyle native ECharts configuration}
\description{Typed configuration for YAxis3DOption.axisLabel.textStyle. Omission inherits existing values; explicit NULL clears a value.}
\usage{YAxis3DOptionAxisLabelTextStyle(`borderColor` = .pe_missing, `borderWidth` = .pe_missing, `color` = .pe_missing, `fontFamily` = .pe_missing, `fontSize` = .pe_missing, `fontWeight` = .pe_missing)}
\arguments{
\item{borderColor}{The border color of the text. Native path: borderColor. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{borderWidth}{The border width of the text. Native path: borderWidth. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{color}{Color of axis label is set to be [axisLine.lineStyle.color](../option-gl.md#.axisLine.lineStyle.color) by default. Callback function is supported, in the following format:

```
(val: string) => Color
```

Parameter is the text of label, and return value is the color. See the following example:

```
textStyle: \{
    color: function (value, index) \{
        return value >= 0 ? 'green' : 'red';
    \}
\}
``` Native path: color. Native declaration: Color|Function. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{fontFamily}{The font family of the text. Native path: fontFamily. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{fontSize}{The font size of the text. Native path: fontSize. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{fontWeight}{The font thick weight of the text.

**Optional:**

*   `'normal'`
*   `'bold'`
*   `'bolder'`
*   `'lighter'`
*   100 | 200 | 300 | 400... Native path: fontWeight. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
