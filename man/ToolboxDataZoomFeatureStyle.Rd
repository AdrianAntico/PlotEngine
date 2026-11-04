\name{ToolboxDataZoomFeatureStyle}
\alias{ToolboxDataZoomFeatureStyle}
\title{ToolboxDataZoomFeatureStyle native ECharts configuration}
\description{Typed configuration for ToolboxDataZoomFeatureOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{ToolboxDataZoomFeatureStyle(`brushStyle` = .pe_missing, `emphasis` = .pe_missing, `filterMode` = .pe_missing, `icon` = .pe_missing, `iconStatus` = .pe_missing, `iconStyle` = .pe_missing, `onclick` = .pe_missing, `show` = .pe_missing, `title` = .pe_missing, `type` = .pe_missing, `xAxisId` = .pe_missing, `xAxisIndex` = .pe_missing, `yAxisId` = .pe_missing, `yAxisIndex` = .pe_missing)}
\arguments{
\item{brushStyle}{Controls the native brush style setting of ToolboxDataZoomFeatureOption. Native path: brushStyle. Native declaration: ItemStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Controls the native emphasis setting of ToolboxDataZoomFeatureOption. Native path: emphasis. Native declaration: \{
        iconStyle?: IconStyle;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{filterMode}{Controls the native filter mode setting of ToolboxDataZoomFeatureOption. Native path: filterMode. Native declaration: ('filter') | ('weakFilter') | ('empty') | ('none'). Literal alternatives: \{"string": ["filter", "weakFilter", "empty", "none"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{icon}{Controls the native icon setting of ToolboxDataZoomFeatureOption. Native path: icon. Native declaration: \{
        [key in IconType$1]?: string;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{iconStatus}{Controls the native icon status setting of ToolboxDataZoomFeatureOption. Native path: iconStatus. Native declaration: Partial<Dictionary<DisplayState>>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{iconStyle}{Controls the native icon style setting of ToolboxDataZoomFeatureOption. Native path: iconStyle. Native declaration: IconStyle. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{onclick}{Controls the native onclick setting of ToolboxDataZoomFeatureOption. Native path: onclick. Native declaration: () => void. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Controls the native show setting of ToolboxDataZoomFeatureOption. Native path: show. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{title}{Controls the native title setting of ToolboxDataZoomFeatureOption. Native path: title. Native declaration: \{
        [key in IconType$1]?: string;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of ToolboxDataZoomFeatureOption. Native path: type. Native declaration: IconType$1[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{xAxisId}{Controls the native x axis id setting of ToolboxDataZoomFeatureOption. Native path: xAxisId. Native declaration: ModelFinderIdQuery. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{xAxisIndex}{Controls the native x axis index setting of ToolboxDataZoomFeatureOption. Native path: xAxisIndex. Native declaration: ModelFinderIndexQuery. Literal alternatives: \{"boolean": [false], "string": ["all", "none"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{yAxisId}{Controls the native y axis id setting of ToolboxDataZoomFeatureOption. Native path: yAxisId. Native declaration: ModelFinderIdQuery. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{yAxisIndex}{Controls the native y axis index setting of ToolboxDataZoomFeatureOption. Native path: yAxisIndex. Native declaration: ModelFinderIndexQuery. Literal alternatives: \{"boolean": [false], "string": ["all", "none"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
