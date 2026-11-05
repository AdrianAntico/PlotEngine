\name{links}
\alias{links}
\title{links native ECharts configuration}
\description{Typed configuration for PlotEngineField\_links. Omission inherits existing values; explicit NULL clears a value.}
\usage{links(`blur` = .pe_missing, `childGroupId` = .pe_missing, `emphasis` = .pe_missing, `groupId` = .pe_missing, `id` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `selected` = .pe_missing, `source` = .pe_missing, `target` = .pe_missing, `value` = .pe_missing, `ignoreForceLayout` = .pe_missing, `symbol` = .pe_missing, `symbolSize` = .pe_missing, `edgeLabel` = .pe_missing, `focusNodeAdjacency` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (ChordEdgeStateOption) & ((ChordEdgeStatesMixin)['blur']) | (GraphEdgeStateOption) & ((GraphEdgeStatesMixin)['blur']) | (SankeyEdgeStateOption) & ((ExtraStateOption$2)['blur']). Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption, SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{childGroupId}{Controls the native child group id setting of PlotEngineField_links. Native path: childGroupId. Native declaration: OptionId. Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption, SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (ChordEdgeStateOption) & (ExtraEmphasisState$1) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (GraphEdgeStateOption) & (ExtraEmphasisState) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (SankeyEdgeStateOption) & (\{
        focus?: DefaultEmphasisFocus | 'adjacency' | 'trajectory';
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption, SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{groupId}{Controls the native group id setting of PlotEngineField_links. Native path: groupId. Native declaration: OptionId. Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption, SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of PlotEngineField_links. Native path: id. Native declaration: OptionId. Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption, SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of PlotEngineField_links. Native path: label. Native declaration: SeriesLineLabelOption. Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of PlotEngineField_links. Native path: lineStyle. Native declaration: ChordEdgeLineStyleOption | GraphEdgeLineStyleOption | Object | SankeyEdgeStyleOption. Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption, GraphGLSeriesOption.links, SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of PlotEngineField_links. Native path: name. Native declaration: OptionName. Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption, SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (ChordEdgeStateOption) & ((ChordEdgeStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (GraphEdgeStateOption) & ((GraphEdgeStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (SankeyEdgeStateOption) & ((ExtraStateOption$2)['select']) & (\{
        disabled?: boolean;
    \}). Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption, SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{selected}{Controls the native selected setting of PlotEngineField_links. Native path: selected. Native declaration: boolean. Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption, SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{source}{Name or index of source node. Native path: source. Native declaration: (string) | (number) | string | (string) | (number). Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption, GraphGLSeriesOption.links, SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{target}{Name or index of target node. Native path: target. Native declaration: (string) | (number) | string | (string) | (number). Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption, GraphGLSeriesOption.links, SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of PlotEngineField_links. Native path: value. Native declaration: number | (((OptionDataValueNumeric))[]) | (OptionDataValueNumeric). Literal alternatives: \{"string": ["-"]\}. Other declared type alternatives remain available. Applicable native nodes: ChordEdgeItemOption, GraphEdgeItemOption, GraphGLSeriesOption.links, SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{ignoreForceLayout}{Controls the native ignore force layout setting of PlotEngineField_links. Native path: ignoreForceLayout. Native declaration: boolean. Applicable native nodes: GraphEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbol}{Symbol of both line ends Native path: symbol. Native declaration: (string) | (string[]). Applicable native nodes: GraphEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Controls the native symbol size setting of PlotEngineField_links. Native path: symbolSize. Native declaration: (number) | (number[]). Applicable native nodes: GraphEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{edgeLabel}{Controls the native edge label setting of PlotEngineField_links. Native path: edgeLabel. Native declaration: SeriesLabelOption. Applicable native nodes: SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{focusNodeAdjacency}{Controls the native focus node adjacency setting of PlotEngineField_links. Native path: focusNodeAdjacency. Native declaration: FocusNodeAdjacency. Literal alternatives: \{"string": ["inEdges", "outEdges", "allEdges"]\}. Other declared type alternatives remain available. Applicable native nodes: SankeyEdgeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
