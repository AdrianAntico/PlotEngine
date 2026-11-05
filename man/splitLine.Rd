\name{splitLine}
\alias{splitLine}
\title{splitLine native ECharts configuration}
\description{Typed configuration for PlotEngineField\_splitLine. Omission inherits existing values; explicit NULL clears a value.}
\usage{splitLine(`lineStyle` = .pe_missing, `show` = .pe_missing, `distance` = .pe_missing, `length` = .pe_missing, `interval` = .pe_missing, `showMaxLine` = .pe_missing, `showMinLine` = .pe_missing)}
\arguments{
\item{lineStyle}{Controls the native line style setting of PlotEngineField_splitLine. Native path: lineStyle. Native declaration: LineStyleOption | LineStyleOption<ZRColor | ZRColor[]>. Applicable native nodes: CalendarOption.splitLine, GaugeSeriesOption.splitLine, Grid3DOption.splitLine, SplitLineOption, XAxis3DOption.splitLine, YAxis3DOption.splitLine, ZAxis3DOption.splitLine. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{show}{Controls the native show setting of PlotEngineField_splitLine. Native path: show. Native declaration: boolean. Applicable native nodes: CalendarOption.splitLine, GaugeSeriesOption.splitLine, Grid3DOption.splitLine, SplitLineOption, XAxis3DOption.splitLine, YAxis3DOption.splitLine, ZAxis3DOption.splitLine. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{distance}{Controls the native distance setting of PlotEngineField_splitLine. Native path: distance. Native declaration: number. Applicable native nodes: GaugeSeriesOption.splitLine. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{length}{Can be percent Native path: length. Native declaration: number. Applicable native nodes: GaugeSeriesOption.splitLine. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{interval}{axis scale label is valid in the category axis.

By default, `interval` is automatically calculated to ensure a good display.

It can be set to 0 to force all labels to be displayed.

If the value is `1`, it means "displays a label every other label". If the value is `2`, it means "displays a label between two labels", and so on.

The interval data can be represented by a numerical value or by a callback function. The format of the callback function is as follows:

```
(index:number, value: string) => boolean
```

The first parameter is the index of the class, the second value is the name of the class, and if it is skipped, it returns `false`. Native path: interval. Native declaration: number|Function | CategoryTickLabelSplitIntervalOption | number|Function | number|Function | number|Function. Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Applicable native nodes: Grid3DOption.splitLine, SplitLineOption, XAxis3DOption.splitLine, YAxis3DOption.splitLine, ZAxis3DOption.splitLine. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{showMaxLine}{Controls the native show max line setting of PlotEngineField_splitLine. Native path: showMaxLine. Native declaration: boolean. Applicable native nodes: SplitLineOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{showMinLine}{Controls the native show min line setting of PlotEngineField_splitLine. Native path: showMinLine. Native declaration: boolean. Applicable native nodes: SplitLineOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
