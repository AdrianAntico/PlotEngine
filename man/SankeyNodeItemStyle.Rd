\name{SankeyNodeItemStyle}
\alias{SankeyNodeItemStyle}
\title{SankeyNodeItemStyle native ECharts configuration}
\description{Typed configuration for SankeyNodeItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{SankeyNodeItemStyle(`blur` = .pe_missing, `childGroupId` = .pe_missing, `depth` = .pe_missing, `draggable` = .pe_missing, `emphasis` = .pe_missing, `focusNodeAdjacency` = .pe_missing, `groupId` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `localX` = .pe_missing, `localY` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `selected` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: StateOption & StatesMixin['blur']. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{childGroupId}{Controls the native child group id setting of SankeyNodeItemOption. Native path: childGroupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{depth}{Controls the native depth setting of SankeyNodeItemOption. Native path: depth. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{draggable}{Controls the native draggable setting of SankeyNodeItemOption. Native path: draggable. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: StateOption & StatesMixin['emphasis'] & \{
           
                                               
          
                                                                     
                                                 
                                  
          
                                           
           
        blurScope?: BlurScope;
           
                                         
           
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{focusNodeAdjacency}{Controls the native focus node adjacency setting of SankeyNodeItemOption. Native path: focusNodeAdjacency. Native declaration: FocusNodeAdjacency. Literal alternatives: \{"string": ["inEdges", "outEdges", "allEdges"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{groupId}{Controls the native group id setting of SankeyNodeItemOption. Native path: groupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of SankeyNodeItemOption. Native path: id. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of SankeyNodeItemOption. Native path: itemStyle. Native declaration: ItemStyleOption<TCbParams>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of SankeyNodeItemOption. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{localX}{Controls the native local x setting of SankeyNodeItemOption. Native path: localX. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{localY}{Controls the native local y setting of SankeyNodeItemOption. Native path: localY. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of SankeyNodeItemOption. Native path: name. Native declaration: OptionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: StateOption & StatesMixin['select'] & \{
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selected}{Controls the native selected setting of SankeyNodeItemOption. Native path: selected. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of SankeyNodeItemOption. Native path: value. Native declaration: T[] | T. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
