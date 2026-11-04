\name{MarkLine1DDataItemStyle}
\alias{MarkLine1DDataItemStyle}
\title{MarkLine1DDataItemStyle native ECharts configuration}
\description{Typed configuration for MarkLine1DDataItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{MarkLine1DDataItemStyle(`blur` = .pe_missing, `emphasis` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `symbol` = .pe_missing, `symbolOffset` = .pe_missing, `symbolRotate` = .pe_missing, `symbolSize` = .pe_missing, `type` = .pe_missing, `valueDim` = .pe_missing, `valueIndex` = .pe_missing, `xAxis` = .pe_missing, `yAxis` = .pe_missing, `z2` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (MarkLineStateOption) & (unknown). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (MarkLineStateOption) & (unknown) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{itemStyle for symbol Native path: itemStyle. Native declaration: ItemStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of MarkLine1DDataItemOption. Native path: label. Native declaration: SeriesLineLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of MarkLine1DDataItemOption. Native path: lineStyle. Native declaration: LineStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of MarkLine1DDataItemOption. Native path: name. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (MarkLineStateOption) & (unknown) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{Symbol for both two ends Native path: symbol. Native declaration: (string[]) | (string). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of MarkLine1DDataItemOption. Native path: symbolOffset. Native declaration: (number) | (string) | ((number | string)[]). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of MarkLine1DDataItemOption. Native path: symbolRotate. Native declaration: (number[]) | (number). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Controls the native symbol size setting of MarkLine1DDataItemOption. Native path: symbolSize. Native declaration: (number[]) | (number). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of MarkLine1DDataItemOption. Native path: type. Native declaration: MarkerStatisticType. Literal alternatives: \{"string": ["average", "min", "max", "median"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{valueDim}{Controls the native value dim setting of MarkLine1DDataItemOption. Native path: valueDim. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{valueIndex}{When using statistic method with type. valueIndex and valueDim can be specify which dim the statistic is used on. Native path: valueIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{xAxis}{Controls the native x axis setting of MarkLine1DDataItemOption. Native path: xAxis. Native declaration: (number) | (string). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{yAxis}{Controls the native y axis setting of MarkLine1DDataItemOption. Native path: yAxis. Native declaration: (number) | (string). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z2}{Controls the native z2 setting of MarkLine1DDataItemOption. Native path: z2. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
