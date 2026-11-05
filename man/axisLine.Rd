\name{axisLine}
\alias{axisLine}
\title{axisLine native ECharts configuration}
\description{Typed configuration for PlotEngineField\_axisLine. Omission inherits existing values; explicit NULL clears a value.}
\usage{axisLine(`breakLine` = .pe_missing, `lineStyle` = .pe_missing, `onZero` = .pe_missing, `onZeroAxisIndex` = .pe_missing, `show` = .pe_missing, `symbol` = .pe_missing, `symbolOffset` = .pe_missing, `symbolSize` = .pe_missing, `roundCap` = .pe_missing, `interval` = .pe_missing)}
\arguments{
\item{breakLine}{Controls the native break line setting of PlotEngineField_axisLine. Native path: breakLine. Native declaration: boolean. Applicable native nodes: AxisLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of PlotEngineField_axisLine. Native path: lineStyle. Native declaration: LineStyleOption | (Omit<LineStyleOption, 'color'>) & (\{
            color?: GaugeColorStop[];
        \}). Applicable native nodes: AxisLineOption, GaugeSeriesOption.axisLine, Grid3DOption.axisLine, XAxis3DOption.axisLine, YAxis3DOption.axisLine, ZAxis3DOption.axisLine. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{onZero}{Controls the native on zero setting of PlotEngineField_axisLine. Native path: onZero. Native declaration: (boolean) | ('auto'). Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Applicable native nodes: AxisLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{onZeroAxisIndex}{Controls the native on zero axis index setting of PlotEngineField_axisLine. Native path: onZeroAxisIndex. Native declaration: number. Applicable native nodes: AxisLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Controls the native show setting of PlotEngineField_axisLine. Native path: show. Native declaration: (boolean) | ('auto') | boolean | boolean | boolean | boolean | boolean. Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Applicable native nodes: AxisLineOption, GaugeSeriesOption.axisLine, Grid3DOption.axisLine, XAxis3DOption.axisLine, YAxis3DOption.axisLine, ZAxis3DOption.axisLine. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{Controls the native symbol setting of PlotEngineField_axisLine. Native path: symbol. Native declaration: (string) | ([string, string]). Applicable native nodes: AxisLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of PlotEngineField_axisLine. Native path: symbolOffset. Native declaration: (string) | (number) | ((string | number)[]). Applicable native nodes: AxisLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Controls the native symbol size setting of PlotEngineField_axisLine. Native path: symbolSize. Native declaration: number[]. Applicable native nodes: AxisLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{roundCap}{Controls the native round cap setting of PlotEngineField_axisLine. Native path: roundCap. Native declaration: boolean. Applicable native nodes: GaugeSeriesOption.axisLine. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{interval}{axis scale label is valid in the category axis.

By default, `interval` is automatically calculated to ensure a good display.

It can be set to 0 to force all labels to be displayed.

If the value is `1`, it means "displays a label every other label". If the value is `2`, it means "displays a label between two labels", and so on.

The interval data can be represented by a numerical value or by a callback function. The format of the callback function is as follows:

```
(index:number, value: string) => boolean
```

The first parameter is the index of the class, the second value is the name of the class, and if it is skipped, it returns `false`. Native path: interval. Native declaration: number|Function. Applicable native nodes: Grid3DOption.axisLine, XAxis3DOption.axisLine, YAxis3DOption.axisLine, ZAxis3DOption.axisLine. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
