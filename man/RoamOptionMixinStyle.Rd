\name{RoamOptionMixinStyle}
\alias{RoamOptionMixinStyle}
\title{RoamOptionMixinStyle native ECharts configuration}
\description{Typed configuration for RoamOptionMixin. Omission inherits existing values; explicit NULL clears a value.}
\usage{RoamOptionMixinStyle(`center` = .pe_missing, `nodeScaleRatio` = .pe_missing, `roam` = .pe_missing, `roamTrigger` = .pe_missing, `scaleLimit` = .pe_missing, `zoom` = .pe_missing)}
\arguments{
\item{center}{@see VIEW_COORD_SYS_CENTER_ZOOM_DEFINITION Native path: center. Native declaration: (number | string)[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{nodeScaleRatio}{Symbol size scale ratio on roaming. Native path: nodeScaleRatio. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{roam}{If enable roam. can be specified 'scale' or 'move' Native path: roam. Native declaration: (boolean) | ('pan') | ('move') | ('zoom') | ('scale'). Literal alternatives: \{"string": ["pan", "move", "zoom", "scale"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{roamTrigger}{Hover over an area where roaming is triggered. - if `null`/`undefined`, the trigger area is the intersection of "self bounding rect" and "clipping rect (if any)". - if 'global', the trigger area is the intersection of "the entire canvas" and "clipping rect (if any)". NOTE: The clipping rect, which can be enabled by `clip: true`, is typically the layout rect. The layout rect is typically determined by option `left`/`right`/`top`/`bottom`/`width`/`height`, some components/series, such as `geo` and `series.map` can also be determined by `layoutCenter`/`layoutSize`, and may modified by `preserveAspect`. PENDING: do we need to support to only trigger roaming on the shapes themselves, rather than the bounding rect? PENDING: do we need to support to check by the laytout rect? But in this case, `roamTrigger: 'global', clip: true` is more reasonable. Native path: roamTrigger. Native declaration: ('global') | ('selfRect') | (NullUndefined$1). Literal alternatives: \{"string": ["global", "selfRect"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{scaleLimit}{Limit of `zoom`. The name is inconsistent for historical reason. Native path: scaleLimit. Native declaration: \{
        min?: number;
        max?: number;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zoom}{Current transformation scale. Default is 1. @see VIEW_COORD_SYS_CENTER_ZOOM_DEFINITION Native path: zoom. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
