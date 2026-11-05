\name{focus}
\alias{focus}
\title{focus native ECharts configuration}
\description{Typed configuration for PlotEngineField\_focus. Omission inherits existing values; explicit NULL clears a value.}
\usage{focus(`blur` = .pe_missing, `emphasis` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `value` = .pe_missing, `category` = .pe_missing, `cursor` = .pe_missing, `draggable` = .pe_missing, `fixed` = .pe_missing, `symbol` = .pe_missing, `symbolKeepAspect` = .pe_missing, `symbolOffset` = .pe_missing, `symbolRotate` = .pe_missing, `symbolSize` = .pe_missing, `x` = .pe_missing, `y` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (ChordNodeStateOption) & ((ChordStatesMixin)['blur']) | (GraphNodeStateOption) & ((GraphNodeStatesMixin)['blur']). Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (ChordNodeStateOption) & (ExtraEmphasisState$1) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (GraphNodeStateOption) & (ExtraEmphasisState) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of PlotEngineField_focus. Native path: id. Native declaration: string. Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of PlotEngineField_focus. Native path: itemStyle. Native declaration: ChordItemStyleOption<(never)> | ItemStyleOption<(never)>. Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of PlotEngineField_focus. Native path: label. Native declaration: ChordNodeLabelOption | SeriesLabelOption. Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of PlotEngineField_focus. Native path: name. Native declaration: string. Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (ChordNodeStateOption) & ((ChordStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (GraphNodeStateOption) & ((GraphNodeStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}). Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of PlotEngineField_focus. Native path: value. Native declaration: ChordDataValue | GraphDataValue. Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{category}{Index or name of category Native path: category. Native declaration: (number) | (string). Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{cursor}{Controls the native cursor setting of PlotEngineField_focus. Native path: cursor. Native declaration: string. Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{draggable}{Controls the native draggable setting of PlotEngineField_focus. Native path: draggable. Native declaration: boolean. Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{fixed}{If this node is fixed during force layout. Native path: fixed. Native declaration: boolean. Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{type of symbol, like `cirlce`, `rect`, or custom path and image. Native path: symbol. Native declaration: (string) | (never). Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolKeepAspect}{Controls the native symbol keep aspect setting of PlotEngineField_focus. Native path: symbolKeepAspect. Native declaration: boolean. Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of PlotEngineField_focus. Native path: symbolOffset. Native declaration: (string) | (number) | ((string | number)[]) | (never). Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of PlotEngineField_focus. Native path: symbolRotate. Native declaration: (number) | (never). Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Size of symbol. Native path: symbolSize. Native declaration: (number) | (number[]) | (never). Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{x}{Fixed x position Native path: x. Native declaration: number. Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{y}{Fixed y position Native path: y. Native declaration: number. Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
