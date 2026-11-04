\name{SankeyEdgeItemStyle}
\alias{SankeyEdgeItemStyle}
\title{SankeyEdgeItemStyle native ECharts configuration}
\description{Typed configuration for SankeyEdgeItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{SankeyEdgeItemStyle(`blur` = .pe_missing, `childGroupId` = .pe_missing, `edgeLabel` = .pe_missing, `emphasis` = .pe_missing, `focusNodeAdjacency` = .pe_missing, `groupId` = .pe_missing, `id` = .pe_missing, `lineStyle` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `selected` = .pe_missing, `source` = .pe_missing, `target` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: StateOption & StatesMixin['blur']. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{childGroupId}{Controls the native child group id setting of SankeyEdgeItemOption. Native path: childGroupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{edgeLabel}{Controls the native edge label setting of SankeyEdgeItemOption. Native path: edgeLabel. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: StateOption & StatesMixin['emphasis'] & \{
           
                                               
          
                                                                     
                                                 
                                  
          
                                           
           
        blurScope?: BlurScope;
           
                                         
           
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{focusNodeAdjacency}{Controls the native focus node adjacency setting of SankeyEdgeItemOption. Native path: focusNodeAdjacency. Native declaration: FocusNodeAdjacency. Literal alternatives: \{"string": ["inEdges", "outEdges", "allEdges"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{groupId}{Controls the native group id setting of SankeyEdgeItemOption. Native path: groupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of SankeyEdgeItemOption. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of SankeyEdgeItemOption. Native path: lineStyle. Native declaration: SankeyEdgeStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of SankeyEdgeItemOption. Native path: name. Native declaration: OptionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: StateOption & StatesMixin['select'] & \{
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selected}{Controls the native selected setting of SankeyEdgeItemOption. Native path: selected. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{source}{Name or index of source node. Native path: source. Native declaration: string | number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{target}{Name or index of target node. Native path: target. Native declaration: string | number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of SankeyEdgeItemOption. Native path: value. Native declaration: T[] | T. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
