\name{TreemapSeriesNodeItemStyle}
\alias{TreemapSeriesNodeItemStyle}
\title{TreemapSeriesNodeItemStyle native ECharts configuration}
\description{Typed configuration for TreemapSeriesNodeItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{TreemapSeriesNodeItemStyle(`blur` = .pe_missing, `children` = .pe_missing, `childrenVisibleMin` = .pe_missing, `color` = .pe_missing, `colorAlpha` = .pe_missing, `colorMappingBy` = .pe_missing, `colorSaturation` = .pe_missing, `cursor` = .pe_missing, `decal` = .pe_missing, `emphasis` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `upperLabel` = .pe_missing, `value` = .pe_missing, `visibleMin` = .pe_missing, `visualDimension` = .pe_missing, `visualMax` = .pe_missing, `visualMin` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: StateOption & StatesMixin['blur']. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{children}{Controls the native children setting of TreemapSeriesNodeItemOption. Native path: children. Native declaration: TreemapSeriesNodeItemOption[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{childrenVisibleMin}{Children will not be shown when area size of a node is smaller than this value (unit: px square). Native path: childrenVisibleMin. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{color}{Controls the native color setting of TreemapSeriesNodeItemOption. Native path: color. Native declaration: ColorString[] | 'none'. Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorAlpha}{Controls the native color alpha setting of TreemapSeriesNodeItemOption. Native path: colorAlpha. Native declaration: number[] | 'none'. Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorMappingBy}{@deprecated Use colorBy instead Native path: colorMappingBy. Native declaration: 'value' | 'index' | 'id'. Literal alternatives: \{"string": ["value", "index", "id"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorSaturation}{Controls the native color saturation setting of TreemapSeriesNodeItemOption. Native path: colorSaturation. Native declaration: number[] | 'none'. Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{cursor}{Controls the native cursor setting of TreemapSeriesNodeItemOption. Native path: cursor. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{decal}{Controls the native decal setting of TreemapSeriesNodeItemOption. Native path: decal. Native declaration: DecalObject[] | 'none'. Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: StateOption & StatesMixin['emphasis'] & \{
           
                                               
          
                                                                     
                                                 
                                  
          
                                           
           
        blurScope?: BlurScope;
           
                                         
           
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of TreemapSeriesNodeItemOption. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of TreemapSeriesNodeItemOption. Native path: itemStyle. Native declaration: TreemapSeriesItemStyleOption<TCbParams>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of TreemapSeriesNodeItemOption. Native path: label. Native declaration: TreemapSeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of TreemapSeriesNodeItemOption. Native path: name. Native declaration: OptionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: StateOption & StatesMixin['select'] & \{
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{upperLabel}{Controls the native upper label setting of TreemapSeriesNodeItemOption. Native path: upperLabel. Native declaration: TreemapSeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of TreemapSeriesNodeItemOption. Native path: value. Native declaration: TreemapSeriesDataValue. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{visibleMin}{A node will not be shown when its area size is smaller than this value (unit: px square). Native path: visibleMin. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{visualDimension}{Which dimension will be applied with the visual properties. Native path: visualDimension. Native declaration: number | string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{visualMax}{Controls the native visual max setting of TreemapSeriesNodeItemOption. Native path: visualMax. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{visualMin}{Controls the native visual min setting of TreemapSeriesNodeItemOption. Native path: visualMin. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
