\name{nodes}
\alias{nodes}
\title{nodes native ECharts configuration}
\description{Typed configuration for PlotEngineField\_nodes. Omission inherits existing values; explicit NULL clears a value.}
\usage{nodes(`blur` = .pe_missing, `emphasis` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `value` = .pe_missing, `category` = .pe_missing, `cursor` = .pe_missing, `draggable` = .pe_missing, `fixed` = .pe_missing, `symbol` = .pe_missing, `symbolKeepAspect` = .pe_missing, `symbolOffset` = .pe_missing, `symbolRotate` = .pe_missing, `symbolSize` = .pe_missing, `x` = .pe_missing, `y` = .pe_missing, `childGroupId` = .pe_missing, `depth` = .pe_missing, `focusNodeAdjacency` = .pe_missing, `groupId` = .pe_missing, `localX` = .pe_missing, `localY` = .pe_missing, `selected` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (ChordNodeStateOption) & ((ChordStatesMixin)['blur']) | (GraphNodeStateOption) & ((GraphNodeStatesMixin)['blur']) | (SankeyNodeStateOption) & ((ExtraStateOption$2)['blur']). Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption, SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (ChordNodeStateOption) & (ExtraEmphasisState$1) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (GraphNodeStateOption) & (ExtraEmphasisState) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (SankeyNodeStateOption) & (\{
        focus?: DefaultEmphasisFocus | 'adjacency' | 'trajectory';
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption, SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of PlotEngineField_nodes. Native path: id. Native declaration: string. Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption, SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of PlotEngineField_nodes. Native path: itemStyle. Native declaration: ChordItemStyleOption<(never)> | ItemStyleOption<(never)> | ItemStyleOption<(never)>. Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption, SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of PlotEngineField_nodes. Native path: label. Native declaration: ChordNodeLabelOption | SeriesLabelOption | SeriesLabelOption. Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption, SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of PlotEngineField_nodes. Native path: name. Native declaration: string | OptionName. Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption, SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (ChordNodeStateOption) & ((ChordStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (GraphNodeStateOption) & ((GraphNodeStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (SankeyNodeStateOption) & ((ExtraStateOption$2)['select']) & (\{
        disabled?: boolean;
    \}). Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption, SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of PlotEngineField_nodes. Native path: value. Native declaration: ChordDataValue | GraphDataValue | ((OptionDataValue)[]) | (OptionDataValue). Applicable native nodes: ChordNodeItemOption, GraphNodeItemOption, SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{category}{Index or name of category Native path: category. Native declaration: (number) | (string). Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{cursor}{Controls the native cursor setting of PlotEngineField_nodes. Native path: cursor. Native declaration: string. Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{draggable}{Controls the native draggable setting of PlotEngineField_nodes. Native path: draggable. Native declaration: boolean. Applicable native nodes: GraphNodeItemOption, SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{fixed}{If this node is fixed during force layout. Native path: fixed. Native declaration: boolean. Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{type of symbol, like `cirlce`, `rect`, or custom path and image. Native path: symbol. Native declaration: (string) | (never). Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolKeepAspect}{Controls the native symbol keep aspect setting of PlotEngineField_nodes. Native path: symbolKeepAspect. Native declaration: boolean. Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of PlotEngineField_nodes. Native path: symbolOffset. Native declaration: (string) | (number) | ((string | number)[]) | (never). Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of PlotEngineField_nodes. Native path: symbolRotate. Native declaration: (number) | (never). Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Size of symbol. Native path: symbolSize. Native declaration: (number) | (number[]) | (never). Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{x}{Fixed x position Native path: x. Native declaration: number. Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{y}{Fixed y position Native path: y. Native declaration: number. Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{childGroupId}{Controls the native child group id setting of PlotEngineField_nodes. Native path: childGroupId. Native declaration: OptionId. Applicable native nodes: SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{depth}{Controls the native depth setting of PlotEngineField_nodes. Native path: depth. Native declaration: number. Applicable native nodes: SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{focusNodeAdjacency}{Controls the native focus node adjacency setting of PlotEngineField_nodes. Native path: focusNodeAdjacency. Native declaration: FocusNodeAdjacency. Literal alternatives: \{"string": ["inEdges", "outEdges", "allEdges"]\}. Other declared type alternatives remain available. Applicable native nodes: SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{groupId}{Controls the native group id setting of PlotEngineField_nodes. Native path: groupId. Native declaration: OptionId. Applicable native nodes: SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{localX}{Controls the native local x setting of PlotEngineField_nodes. Native path: localX. Native declaration: number. Applicable native nodes: SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{localY}{Controls the native local y setting of PlotEngineField_nodes. Native path: localY. Native declaration: number. Applicable native nodes: SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selected}{Controls the native selected setting of PlotEngineField_nodes. Native path: selected. Native declaration: boolean. Applicable native nodes: SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
