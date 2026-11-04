\name{ToolboxBrushFeatureStyle}
\alias{ToolboxBrushFeatureStyle}
\title{ToolboxBrushFeatureStyle native ECharts configuration}
\description{Typed configuration for ToolboxBrushFeatureOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{ToolboxBrushFeatureStyle(`emphasis` = .pe_missing, `icon` = .pe_missing, `iconStatus` = .pe_missing, `iconStyle` = .pe_missing, `onclick` = .pe_missing, `show` = .pe_missing, `title` = .pe_missing, `type` = .pe_missing)}
\arguments{
\item{emphasis}{Controls the native emphasis setting of ToolboxBrushFeatureOption. Native path: emphasis. Native declaration: \{
        iconStyle?: IconStyle;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{icon}{Controls the native icon setting of ToolboxBrushFeatureOption. Native path: icon. Native declaration: \{
        [key in IconType]?: string;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{iconStatus}{Controls the native icon status setting of ToolboxBrushFeatureOption. Native path: iconStatus. Native declaration: Partial<Dictionary<DisplayState>>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{iconStyle}{Controls the native icon style setting of ToolboxBrushFeatureOption. Native path: iconStyle. Native declaration: IconStyle. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{onclick}{Controls the native onclick setting of ToolboxBrushFeatureOption. Native path: onclick. Native declaration: () => void. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Controls the native show setting of ToolboxBrushFeatureOption. Native path: show. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{title}{Controls the native title setting of ToolboxBrushFeatureOption. Native path: title. Native declaration: \{
        [key in IconType]?: string;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of ToolboxBrushFeatureOption. Native path: type. Native declaration: IconType[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
