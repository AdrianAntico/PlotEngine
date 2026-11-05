\name{grid3D}
\alias{grid3D}
\title{grid3D native ECharts configuration}
\description{Typed configuration for PlotEngineField\_grid3D. Omission inherits existing values; explicit NULL clears a value.}
\usage{grid3D(`axisLabel` = .pe_missing, `axisLine` = .pe_missing, `axisPointer` = .pe_missing, `axisTick` = .pe_missing, `bottom` = .pe_missing, `boxDepth` = .pe_missing, `boxHeight` = .pe_missing, `boxWidth` = .pe_missing, `environment` = .pe_missing, `height` = .pe_missing, `left` = .pe_missing, `light` = .pe_missing, `postEffect` = .pe_missing, `right` = .pe_missing, `show` = .pe_missing, `splitArea` = .pe_missing, `splitLine` = .pe_missing, `temporalSuperSampling` = .pe_missing, `top` = .pe_missing, `viewControl` = .pe_missing, `width` = .pe_missing, `zlevel` = .pe_missing)}
\arguments{
\item{axisLabel}{Settings related to axis label. Native path: axisLabel. Native declaration: Object. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{axisLine}{Settings related to axis line. Native path: axisLine. Native declaration: Object. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{axisPointer}{Configurations for axis pointer. Native path: axisPointer. Native declaration: Object. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{axisTick}{Settings related to axis tick. Native path: axisTick. Native declaration: Object. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{bottom}{Distance between component and the bottom side of the container.

`bottom` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`.

Adaptive by default. Native path: bottom. Native declaration: string|number. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{boxDepth}{3D cartesian coordinate system depth in a 3D scene. Native path: boxDepth. Native declaration: number. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{boxHeight}{3D cartesian coordinate system height in a 3D scene. Native path: boxHeight. Native declaration: number. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{boxWidth}{3D cartesian coordinate system width in a 3D scene. With [viewControl.distance](option-gl.grid3D.md#viewControl.distance) you can get the most appropriate display size. Native path: boxWidth. Native declaration: number. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{environment}{Environment map. Support for solid colors, gradual colors, URL of panoramic texture. The default is `'auto'`, which is used as the environment texture when [light.ambientCubemap.texture](option-gl.grid3D.md#light.ambientCubemap.texture) is configured. Otherwise, the environment texture is not displayed.

Example:

```
// Configure as a panoramic texture
environment: 'asset/starfield.jpg'
// Configured as a solid black background
environment: '#000'
// Configured as a background with a vertical gradient
environment: new echarts.graphic.LinearGradient(0, 0, 0, 1, [\{
  offset: 0, color: '#00aaff' // Sky color
\}, \{
  offset: 0.7, color: '#998866' // Ground color
\}, \{
  offset: 1, color: '#998866' // Ground color
\}], false)

``` Native path: environment. Native declaration: string. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{height}{The height of the view of the component. Native path: height. Native declaration: string|number. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{left}{Distance between component and the left side of the container.

`left` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`; and it can also be `'left'`, `'center'`, or `'right'`.

If the `left` value is set to be `'left'`, `'center'`, or `'right'`, then the component will be aligned automatically based on position. Native path: left. Native declaration: string|number. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{light}{Light related settings. Invalid when [shading](option-gl.grid3D.md#shading) is 'color'.

The lighting settings affect the components and all the charts on the component's coordinate system.

A reasonable lighting setting can make the brightness and darkness of the whole scene richer and more layered. Native path: light. Native declaration: Object. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{postEffect}{Post-processing effects related configuration. It can add effects such as highlights, depth of field, screen space ambient occlusion (SSAO), toning to the picture. And it can make the whole picture more textured.

The following are the differences between closing `postEffect` and opening `postEffect`.

![](../../documents/asset/gl/img/globe-posteffect-disable.png "Disable") ![](../../documents/asset/gl/img/globe-posteffect-enable.png "Enable")

Note that when postEffect is enable, [temporalSuperSampling](option-gl.grid3D.md#temporalSuperSampling) is enable by default. After the picture is still, the picture will continue to be enhanced, including anti-aliasing, depth of field, SSAO, shadows, etc. Native path: postEffect. Native declaration: Object. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{right}{Distance between component and the right side of the container.

`right` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`.

Adaptive by default. Native path: right. Native declaration: string|number. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Whether to display a 3D cartesian coordinate system component. Native path: show. Native declaration: boolean. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{splitArea}{Split area of axis in [grid](../option-gl.md#grid) area. Native path: splitArea. Native declaration: Object. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{splitLine}{Settings related to axis line. Native path: splitLine. Native declaration: Object. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{temporalSuperSampling}{Temporal supersampling. After opening [postEffect](option-gl.grid3D.md#postEffect), WebGL's default MSAA (MultiSampling Anti-Aliasing) will not work, so we need to solve the problem of sampling.

Temporal supersampling is an anti-aliasing method. After the picture is still, it will continue to sample multiple times and taken at several instances inside the pixel and an average color value is calculated, thus achieving anti-aliasing effect. And in this process, ECharts-gl also progressively enhances some of the effects in [postEffect](option-gl.grid3D.md#postEffect) that require sampled guarantees. For example [SSAO](option-gl.grid3D.md#postEffect.SSAO), [Depth of Field](option-gl.grid3D.md#postEffect.depthOfField), and shadow.

The following is the difference between not opening `temporalSuperSampling` and opening `temporalSuperSampling`.

![](../../documents/asset/gl/img/surface-no-taa.png "No AA") ![](../../documents/asset/gl/img/surface-taa.png "AA") Native path: temporalSuperSampling. Native declaration: Object. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{top}{Distance between component and the top side of the container.

`top` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`; and it can also be `'top'`, `'middle'`, or `'bottom'`.

If the `top` value is set to be `'top'`, `'middle'`, or `'bottom'`, then the component will be aligned automatically based on position. Native path: top. Native declaration: string|number. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{viewControl}{`viewControl` is used for mouse rotation, zooming, and other perspective control. Native path: viewControl. Native declaration: Object. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{width}{The width of the view of the component. Native path: width. Native declaration: string|number. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zlevel}{The layer in which the component is located.

`zlevel` is used to make layers with Canvas. Graphical elements with different `zlevel` values will be placed in different Canvases, which is a common optimization technique. We can put those frequently changed elements (like those with animations) to a separate `zlevel`. Notice that too many Canvases will increase memory cost, and should be used carefully on mobile phones to avoid the crash.

Canvases with bigger `zlevel` will be placed on Canvases with smaller `zlevel`.

**Note:** The layers of the components in echarts-gl need to be separated from the layers of the components in echarts. The same `zlevel` cannot be used for both WebGL and Canvas drawing at the same time. Native path: zlevel. Native declaration: number. Applicable native nodes: Grid3DOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
