\name{magicType}
\alias{magicType}
\title{magicType native ECharts configuration}
\description{Typed configuration for PlotEngineField\_magicType. Omission inherits existing values; explicit NULL clears a value.}
\usage{magicType(`emphasis` = .pe_missing, `icon` = .pe_missing, `iconStatus` = .pe_missing, `iconStyle` = .pe_missing, `onclick` = .pe_missing, `option` = .pe_missing, `seriesIndex` = .pe_missing, `show` = .pe_missing, `title` = .pe_missing, `type` = .pe_missing)}
\arguments{
\item{emphasis}{Controls the native emphasis setting of PlotEngineField_magicType. Native path: emphasis. Native declaration: \{
        iconStyle?: IconStyle;
    \}. Applicable native nodes: ToolboxMagicTypeFeatureOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{icon}{Icon group Native path: icon. Native declaration: \{
        [key in IconType$2]?: string;
    \}. Applicable native nodes: ToolboxMagicTypeFeatureOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{iconStatus}{Controls the native icon status setting of PlotEngineField_magicType. Native path: iconStatus. Native declaration: Partial<Dictionary<DisplayState>>. Applicable native nodes: ToolboxMagicTypeFeatureOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{iconStyle}{Controls the native icon style setting of PlotEngineField_magicType. Native path: iconStyle. Native declaration: IconStyle. Applicable native nodes: ToolboxMagicTypeFeatureOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{onclick}{Controls the native onclick setting of PlotEngineField_magicType. Native path: onclick. Native declaration: () => void. Applicable native nodes: ToolboxMagicTypeFeatureOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{option}{Controls the native option setting of PlotEngineField_magicType. Native path: option. Native declaration: \{
        [key in IconType$2]?: SeriesOption;
    \}. Applicable native nodes: ToolboxMagicTypeFeatureOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{seriesIndex}{Map of seriesType: seriesIndex Native path: seriesIndex. Native declaration: \{
        line?: number;
        bar?: number;
    \}. Applicable native nodes: ToolboxMagicTypeFeatureOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Controls the native show setting of PlotEngineField_magicType. Native path: show. Native declaration: boolean. Applicable native nodes: ToolboxMagicTypeFeatureOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{title}{Controls the native title setting of PlotEngineField_magicType. Native path: title. Native declaration: \{
        [key in TitleType]?: string;
    \}. Applicable native nodes: ToolboxMagicTypeFeatureOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of PlotEngineField_magicType. Native path: type. Native declaration: IconType$2[]. Applicable native nodes: ToolboxMagicTypeFeatureOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
