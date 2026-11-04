\name{Lines3DSeriesOptionEffectStyle}
\alias{Lines3DSeriesOptionEffectStyle}
\title{Lines3DSeriesOptionEffectStyle native ECharts configuration}
\description{Typed configuration for Lines3DSeriesOption.effect. Omission inherits existing values; explicit NULL clears a value.}
\usage{Lines3DSeriesOptionEffectStyle(`constantSpeed` = .pe_missing, `period` = .pe_missing, `show` = .pe_missing, `spotIntensity` = .pe_missing, `trailColor` = .pe_missing, `trailLength` = .pe_missing, `trailOpacity` = .pe_missing, `trailWidth` = .pe_missing)}
\arguments{
\item{constantSpeed}{Whether the moving animation of the trail of special effect has a constant speed, which unit is dimensioned in 3D space. The [period](../option-gl.md#series-lines.effect.period) will be ignored when it is set to a non-null value. Native path: constantSpeed. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{period}{The duration of the special effect, which unit is second. Native path: period. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Whether to show special effect. It is not displayed by default. Native path: show. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{spotIntensity}{Controls the native spot intensity setting of Lines3DSeriesOption.effect. Native path: spotIntensity. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{trailColor}{The color of the trail, which default is the same as the line color. Native path: trailColor. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{trailLength}{The length of trail of special effect. The values from 0 to 1 could be set. Is the percentage of the length of the line. Native path: trailLength. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{trailOpacity}{The opacity of the trail, which default is the same as line opacity. Native path: trailOpacity. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{trailWidth}{The width of the trail of special effects. Native path: trailWidth. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
