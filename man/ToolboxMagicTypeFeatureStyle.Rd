\name{ToolboxMagicTypeFeatureStyle}
\alias{ToolboxMagicTypeFeatureStyle}
\title{ToolboxMagicTypeFeatureStyle native ECharts configuration}
\description{Typed configuration for ToolboxMagicTypeFeatureOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{ToolboxMagicTypeFeatureStyle(`emphasis` = .pe_missing, `icon` = .pe_missing, `iconStatus` = .pe_missing, `iconStyle` = .pe_missing, `onclick` = .pe_missing, `option` = .pe_missing, `seriesIndex` = .pe_missing, `show` = .pe_missing, `title` = .pe_missing, `type` = .pe_missing)}
\arguments{
\item{emphasis}{Controls the native emphasis setting of ToolboxMagicTypeFeatureOption. Native path: emphasis. Native declaration: \{
        iconStyle?: IconStyle;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{icon}{Icon group Native path: icon. Native declaration: \{
        [key in IconType$2]?: string;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{iconStatus}{Controls the native icon status setting of ToolboxMagicTypeFeatureOption. Native path: iconStatus. Native declaration: Partial<Dictionary<DisplayState>>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{iconStyle}{Controls the native icon style setting of ToolboxMagicTypeFeatureOption. Native path: iconStyle. Native declaration: IconStyle. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{onclick}{Controls the native onclick setting of ToolboxMagicTypeFeatureOption. Native path: onclick. Native declaration: () => void. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{option}{Controls the native option setting of ToolboxMagicTypeFeatureOption. Native path: option. Native declaration: \{
        [key in IconType$2]?: SeriesOption;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{seriesIndex}{Map of seriesType: seriesIndex Native path: seriesIndex. Native declaration: \{
        line?: number;
        bar?: number;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Controls the native show setting of ToolboxMagicTypeFeatureOption. Native path: show. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{title}{Controls the native title setting of ToolboxMagicTypeFeatureOption. Native path: title. Native declaration: \{
        [key in TitleType]?: string;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of ToolboxMagicTypeFeatureOption. Native path: type. Native declaration: IconType$2[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
