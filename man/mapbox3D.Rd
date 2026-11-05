\name{mapbox3D}
\alias{mapbox3D}
\title{mapbox3D native ECharts configuration}
\description{Typed configuration for PlotEngineField\_mapbox3D. Omission inherits existing values; explicit NULL clears a value.}
\usage{mapbox3D(`altitudeScale` = .pe_missing, `bearing` = .pe_missing, `boxHeight` = .pe_missing, `center` = .pe_missing, `colorMaterial` = .pe_missing, `lambertMaterial` = .pe_missing, `light` = .pe_missing, `pitch` = .pe_missing, `postEffect` = .pe_missing, `realisticMaterial` = .pe_missing, `shading` = .pe_missing, `style` = .pe_missing, `temporalSuperSampling` = .pe_missing, `zlevel` = .pe_missing, `zoom` = .pe_missing)}
\arguments{
\item{altitudeScale}{The zoom of the altitude Scale. Native path: altitudeScale. Native declaration: number. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{bearing}{Sets the bearing angle of the map. See [https://www.mapbox.com/mapbox-gl-js/style-spec/#root-bearing](https://www.mapbox.com/mapbox-gl-js/style-spec/#root-bearing) Native path: bearing. Native declaration: number. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{boxHeight}{Controls the native box height setting of PlotEngineField_mapbox3D. Native path: boxHeight. Native declaration: string. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{center}{Sets the longitude and latitude of the center of the map. Longitude and latitude are represented by arrays, for example:

```
mapbox3D: \{
    center: [104.114129, 37.550339],
    zoom: 3
\}
``` Native path: center. Native declaration: Array. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorMaterial}{The color material related configuration item is valid when [shading](option-gl.mapbox3D.md#shading) is `'color'`. Native path: colorMaterial. Native declaration: Object. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lambertMaterial}{The configuration item of the lambert material is valid when [shading](option-gl.mapbox3D.md#shading) is `'lambert'`. Native path: lambertMaterial. Native declaration: Object. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{light}{Light related settings. Invalid when [shading](option-gl.mapbox3D.md#shading) is 'color'.

The lighting settings affect the components and all the charts on the component's coordinate system.

A reasonable lighting setting can make the brightness and darkness of the whole scene richer and more layered. Native path: light. Native declaration: Object. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{pitch}{Sets the pitch angle of the map. The default is `0` means perpendicular to the surface of the map. The greater value is `60`. See [https://www.mapbox.com/mapbox-gl-js/style-spec/#root-pitch](https://www.mapbox.com/mapbox-gl-js/style-spec/#root-pitch) Native path: pitch. Native declaration: number. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{postEffect}{Post-processing effects related configuration. It can add effects such as highlights, depth of field, screen space ambient occlusion (SSAO), toning to the picture. And it can make the whole picture more textured.

The following are the differences between closing `postEffect` and opening `postEffect`.

![](../../documents/asset/gl/img/globe-posteffect-disable.png "Disable") ![](../../documents/asset/gl/img/globe-posteffect-enable.png "Enable")

Note that when postEffect is enable, [temporalSuperSampling](option-gl.mapbox3D.md#temporalSuperSampling) is enable by default. After the picture is still, the picture will continue to be enhanced, including anti-aliasing, depth of field, SSAO, shadows, etc. Native path: postEffect. Native declaration: Object. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{realisticMaterial}{The configuration item of the realistic material is valid when [shading](option-gl.mapbox3D.md#shading) is `'realistic'`. Native path: realisticMaterial. Native declaration: Object. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{shading}{The coloring effect of 3D graphics in mapbox3D. The following three coloring methods are supported in echarts-gl:

*   `'color'` Only display colors, not affected by other factors such as lighting.

*   `'lambert'` Through the classic \eqn{\backslash}[lambert\eqn{\backslash}] coloring, can express the light and dark that the light shows.

*   `'realistic'` Realistic rendering, combined with [light.ambientCubemap](option-gl.globe.md#light.ambientCubemap) and [postEffect](option-gl.globe.md#postEffect), can improve the quality and texture of the display. \eqn{\backslash}[Physical Based Rendering (PBR)\eqn{\backslash}] ([https://www.marmoset.co/posts/physically-based-rendering-and-you-can-too/](https://www.marmoset.co/posts/physically-based-rendering-and-you-can-too/)) is used in ECharts GL to represent realistic materials. Native path: shading. Native declaration: string. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{style}{Sets the style of the Mapbox map. Same as [https://www.mapbox.com/mapbox-gl-js/style-spec/](https://www.mapbox.com/mapbox-gl-js/style-spec/). Native path: style. Native declaration: string|Object. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{temporalSuperSampling}{Temporal supersampling. After opening [postEffect](option-gl.mapbox3D.md#postEffect), WebGL's default MSAA (MultiSampling Anti-Aliasing) will not work, so we need to solve the problem of sampling.

Temporal supersampling is an anti-aliasing method. After the picture is still, it will continue to sample multiple times and taken at several instances inside the pixel and an average color value is calculated, thus achieving anti-aliasing effect. And in this process, ECharts-gl also progressively enhances some of the effects in [postEffect](option-gl.mapbox3D.md#postEffect) that require sampled guarantees. For example [SSAO](option-gl.mapbox3D.md#postEffect.SSAO), [Depth of Field](option-gl.mapbox3D.md#postEffect.depthOfField), and shadow.

The following is the difference between not opening `temporalSuperSampling` and opening `temporalSuperSampling`.

![](../../documents/asset/gl/img/surface-no-taa.png "No AA") ![](../../documents/asset/gl/img/surface-taa.png "AA") Native path: temporalSuperSampling. Native declaration: Object. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zlevel}{Controls the native zlevel setting of PlotEngineField_mapbox3D. Native path: zlevel. Native declaration: number. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zoom}{Sets the zoom level of the map. See [https://www.mapbox.com/mapbox-gl-js/style-spec/#root-zoom](https://www.mapbox.com/mapbox-gl-js/style-spec/#root-zoom) Native path: zoom. Native declaration: number. Applicable native nodes: Mapbox3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
