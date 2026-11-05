\name{main}
\alias{main}
\title{main native ECharts configuration}
\description{Typed configuration for PlotEngineField\_main. Omission inherits existing values; explicit NULL clears a value.}
\usage{main(`alpha` = .pe_missing, `beta` = .pe_missing, `color` = .pe_missing, `intensity` = .pe_missing, `shadow` = .pe_missing, `shadowQuality` = .pe_missing, `time` = .pe_missing)}
\arguments{
\item{alpha}{The main light source is around the x-axis, which is the angle of up-down rotation. Control the direction of the light with [beta](option-gl.globe.md#light.main.beta).

As the following image show:

![](../../documents/asset/gl/img/light-alpha-beta.png)

The [globe](option-gl.globe.md) component can control the time of sunlight by [time](option-gl.globe.md#light.main.time). Native path: alpha. Native declaration: number. Applicable native nodes: GlobeOption.light.main, Grid3DOption.light.main, Mapbox3DOption.light.main, Maptalks3DOption.light.main, componentLightMixinOption.light.main. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{beta}{The main light source is around the y-axis, which is the angle of the left-right rotation. Native path: beta. Native declaration: number. Applicable native nodes: GlobeOption.light.main, Grid3DOption.light.main, Mapbox3DOption.light.main, Maptalks3DOption.light.main, componentLightMixinOption.light.main. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{color}{The color of the main light source. Native path: color. Native declaration: string. Applicable native nodes: GlobeOption.light.main, Grid3DOption.light.main, Mapbox3DOption.light.main, componentLightMixinOption.light.main. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{intensity}{The intensity of the main light source. Native path: intensity. Native declaration: number. Applicable native nodes: GlobeOption.light.main, Grid3DOption.light.main, Mapbox3DOption.light.main, componentLightMixinOption.light.main. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{shadow}{Whether the main light source displays a shadow. The default is off.

Turning on the shadows can bring more realistic and layered lighting to the scene. But it also increases the operating overhead of the program.

The following two images show the difference between turning on the shadow and turning off the shadow.

![](../../documents/asset/gl/img/geo-shadow.png "Shadow") ![](../../documents/asset/gl/img/geo-no-shadow.png "No Shadow") Native path: shadow. Native declaration: boolean. Applicable native nodes: GlobeOption.light.main, Grid3DOption.light.main, Mapbox3DOption.light.main, componentLightMixinOption.light.main. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{shadowQuality}{The quality of the shadow. You can choose `'low'`, `'medium'`, `'high'`, `'ultra'`

The following two images shows the difference between low quality and high quality shadows.

![](../../documents/asset/gl/img/geo-shadow-low.png "Low") ![](../../documents/asset/gl/img/geo-shadow-high.png "High") Native path: shadowQuality. Native declaration: string. Applicable native nodes: GlobeOption.light.main, Grid3DOption.light.main, Mapbox3DOption.light.main, componentLightMixinOption.light.main. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{time}{The time of sunshine. The current system time is used by default. Native path: time. Native declaration: Date. Applicable native nodes: GlobeOption.light.main. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
