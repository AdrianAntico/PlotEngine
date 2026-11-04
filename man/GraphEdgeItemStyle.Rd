\name{GraphEdgeItemStyle}
\alias{GraphEdgeItemStyle}
\title{GraphEdgeItemStyle native ECharts configuration}
\description{Typed configuration for GraphEdgeItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{GraphEdgeItemStyle(`blur` = .pe_missing, `childGroupId` = .pe_missing, `emphasis` = .pe_missing, `groupId` = .pe_missing, `id` = .pe_missing, `ignoreForceLayout` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `selected` = .pe_missing, `source` = .pe_missing, `symbol` = .pe_missing, `symbolSize` = .pe_missing, `target` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: StateOption & StatesMixin['blur']. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{childGroupId}{Controls the native child group id setting of GraphEdgeItemOption. Native path: childGroupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: StateOption & StatesMixin['emphasis'] & \{
           
                                               
          
                                                                     
                                                 
                                  
          
                                           
           
        blurScope?: BlurScope;
           
                                         
           
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{groupId}{Controls the native group id setting of GraphEdgeItemOption. Native path: groupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of GraphEdgeItemOption. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{ignoreForceLayout}{Controls the native ignore force layout setting of GraphEdgeItemOption. Native path: ignoreForceLayout. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of GraphEdgeItemOption. Native path: label. Native declaration: SeriesLineLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of GraphEdgeItemOption. Native path: lineStyle. Native declaration: GraphEdgeLineStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of GraphEdgeItemOption. Native path: name. Native declaration: OptionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: StateOption & StatesMixin['select'] & \{
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selected}{Controls the native selected setting of GraphEdgeItemOption. Native path: selected. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{source}{Name or index of source node. Native path: source. Native declaration: string | number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{Symbol of both line ends Native path: symbol. Native declaration: string | string[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Controls the native symbol size setting of GraphEdgeItemOption. Native path: symbolSize. Native declaration: number | number[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{target}{Name or index of target node. Native path: target. Native declaration: string | number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of GraphEdgeItemOption. Native path: value. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
