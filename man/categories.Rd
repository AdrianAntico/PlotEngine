\name{categories}
\alias{categories}
\title{categories native ECharts configuration}
\description{Typed configuration for PlotEngineField\_categories. Omission inherits existing values; explicit NULL clears a value.}
\usage{categories(`blur` = .pe_missing, `emphasis` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `symbol` = .pe_missing, `symbolKeepAspect` = .pe_missing, `symbolOffset` = .pe_missing, `symbolRotate` = .pe_missing, `symbolSize` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (GraphNodeStateOption) & ((GraphNodeStatesMixin)['blur']). Applicable native nodes: GraphCategoryItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (GraphNodeStateOption) & (ExtraEmphasisState) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Applicable native nodes: GraphCategoryItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of PlotEngineField_categories. Native path: itemStyle. Native declaration: ItemStyleOption<(never)>. Applicable native nodes: GraphCategoryItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of PlotEngineField_categories. Native path: label. Native declaration: SeriesLabelOption. Applicable native nodes: GraphCategoryItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of PlotEngineField_categories. Native path: name. Native declaration: string. Applicable native nodes: GraphCategoryItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (GraphNodeStateOption) & ((GraphNodeStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}). Applicable native nodes: GraphCategoryItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{type of symbol, like `cirlce`, `rect`, or custom path and image. Native path: symbol. Native declaration: (string) | (never). Applicable native nodes: GraphCategoryItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolKeepAspect}{Controls the native symbol keep aspect setting of PlotEngineField_categories. Native path: symbolKeepAspect. Native declaration: boolean. Applicable native nodes: GraphCategoryItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of PlotEngineField_categories. Native path: symbolOffset. Native declaration: (string) | (number) | ((string | number)[]) | (never). Applicable native nodes: GraphCategoryItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of PlotEngineField_categories. Native path: symbolRotate. Native declaration: (number) | (never). Applicable native nodes: GraphCategoryItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Size of symbol. Native path: symbolSize. Native declaration: (number) | (number[]) | (never). Applicable native nodes: GraphCategoryItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of PlotEngineField_categories. Native path: value. Native declaration: OptionDataValue. Applicable native nodes: GraphCategoryItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
