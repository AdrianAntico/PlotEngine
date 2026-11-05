\name{globe}
\alias{globe}
\title{globe native ECharts configuration}
\description{Typed configuration for PlotEngineField\_globe. Omission inherits existing values; explicit NULL clears a value.}
\usage{globe(`atmosphere` = .pe_missing, `baseColor` = .pe_missing, `baseTexture` = .pe_missing, `bottom` = .pe_missing, `colorMaterial` = .pe_missing, `displacementQuality` = .pe_missing, `displacementScale` = .pe_missing, `displacementTexture` = .pe_missing, `environment` = .pe_missing, `globeOuterRadius` = .pe_missing, `globeRadius` = .pe_missing, `hatchingMaterial` = .pe_missing, `height` = .pe_missing, `heightTexture` = .pe_missing, `lambertMaterial` = .pe_missing, `layers` = .pe_missing, `left` = .pe_missing, `light` = .pe_missing, `postEffect` = .pe_missing, `realisticMaterial` = .pe_missing, `right` = .pe_missing, `shading` = .pe_missing, `show` = .pe_missing, `temporalSuperSampling` = .pe_missing, `top` = .pe_missing, `viewControl` = .pe_missing, `width` = .pe_missing, `zlevel` = .pe_missing)}
\arguments{
\item{atmosphere}{`atmosphere`is used for settings related to the outer atmosphere of the earth。 Native path: atmosphere. Native declaration: Object. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{baseColor}{Controls the native base color setting of PlotEngineField_globe. Native path: baseColor. Native declaration: string. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{baseTexture}{The texture of the globe. Support for the string of image paths, images object or Canvas objects.

It also supports to use an echarts example as a texture directly, in which case mouse actions on Earth will be linked to the echarts instance used on the texture.

Example:

```
// Use the globe's texture image
baseTexture: 'asset/earth.jpg'

// Use the world map example of echarts as a texture.
var canvas = document.createElement('canvas');
var mapChart = echarts.init(canvas, null, \{
    width: 4096, height: 2048
\});
mapChart.setOption(\{
    series : [
        \{
            type: 'map',
            map: 'world',
            // Draw full size echarts example
            top: 0, left: 0,
            right: 0, bottom: 0,
            boundingCoords: [[-180, 90], [180, -90]]
        \}
    ]
\});
...
baseTexture: mapChart

``` Native path: baseTexture. Native declaration: string|HTMLImageElement|HTMLCanvasElement|EChartsInstance. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{bottom}{Distance between component and the bottom side of the container.

`bottom` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`.

Adaptive by default. Native path: bottom. Native declaration: string|number. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{colorMaterial}{The color material related configuration item is valid when [shading](option-gl.globe.md#shading) is `'color'`. Native path: colorMaterial. Native declaration: Object. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{displacementQuality}{The quality of the globe's vertex displacement. Support for `'low'`, `'medium'`, `'high'`, `'ultra'` settings.Higher quality can show more ground height detail. The following two images show the effects of different `displacementQuality`.

![](../../documents/asset/gl/img/displacement-low.png "Low") ![](../../documents/asset/gl/img/displacement-ultra.png "Ultra") Native path: displacementQuality. Native declaration: string. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{displacementScale}{The displacement map of the globe's vertex. The default is 0, which means no displacement. The following two images show the effects of setting different `displacementScale`.

![](../../documents/asset/gl/img/displacement-disable.png "Scale: 0") ![](../../documents/asset/gl/img/displacement-enable.png "Scale: 0.1") Native path: displacementScale. Native declaration: number. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{displacementTexture}{The displacement texture of the vertices of the globe, the default is the same as a heightTexture

Compared to bump maps, The displacement of the vertex is to directly shift the vertices according to the texture. Valid when [displaymentScale](option-gl.globe.md#displaymentScale) is greater than 0. Native path: displacementTexture. Native declaration: string|HTMLImageElement|HTMLCanvasElement. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{environment}{Environment map. Support for solid colors, gradual colors, URL of panoramic texture. The default is `'auto'`, which is used as the environment texture when [light.ambientCubemap.texture](../option-gl.md#.light.ambientCubemap.texture) is configured. Otherwise, the environment texture is not displayed.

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

``` Native path: environment. Native declaration: string. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{globeOuterRadius}{The outer radius of the globe. This area between `globeRadius` and `globeOuterRadius` will be used to display 3D histograms, scatter plots, etc. Native path: globeOuterRadius. Native declaration: number. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{globeRadius}{The radius of the globe. The unit is relative to the three-dimensional space, related to [viewControl.distance](option-gl.globe.md#viewControl.distance). Native path: globeRadius. Native declaration: number. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{hatchingMaterial}{Controls the native hatching material setting of PlotEngineField_globe. Native path: hatchingMaterial. Native declaration: Typed nested option, target selector, or native open value as declared.. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{height}{The height of the view of the component. Native path: height. Native declaration: string|number. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{heightTexture}{The high texture of the globe. High textures can be used to match [Bump Map](https://zh.wikipedia.org/wiki/\%E5\%87\%B9\%E5\%87\%B8\%E8\%B4\%B4\%E5\%9B\%BE) to show the light and dark details of the Earth's surface. The following two images show the difference between using `heightTexture` and not using `heightTexuture`.

![](../../documents/asset/gl/img/heightmap-enable.png)

![](../../documents/asset/gl/img/heightmap-disable.png) Native path: heightTexture. Native declaration: string|HTMLImageElement|HTMLCanvasElement. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{lambertMaterial}{The configuration item of the lambert material is valid when [shading](option-gl.globe.md#shading) is `'lambert'`. Native path: lambertMaterial. Native declaration: Object. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{layers}{Configuration of the Earth's Surface Layer. You can use this configuration item to add clouds, or to supplement [baseTexture](<option-gl.globe.md# baseTexture>) to draw the outline of the country, and so on. Native path: layers. Native declaration: Array. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{left}{Distance between component and the left side of the container.

`left` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`; and it can also be `'left'`, `'center'`, or `'right'`.

If the `left` value is set to be `'left'`, `'center'`, or `'right'`, then the component will be aligned automatically based on position. Native path: left. Native declaration: string|number. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{light}{Light related settings. Invalid when [shading](option-gl.globe.md#shading) is 'color'.

The lighting settings affect the components and all the charts on the component's coordinate system.

A reasonable lighting setting can make the brightness and darkness of the whole scene richer and more layered. Native path: light. Native declaration: Object. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{postEffect}{Post-processing effects related configuration. It can add effects such as highlights, depth of field, screen space ambient occlusion (SSAO), toning to the picture. And it can make the whole picture more textured.

The following are the differences between closing `postEffect` and opening `postEffect`.

![](../../documents/asset/gl/img/globe-posteffect-disable.png "Disable") ![](../../documents/asset/gl/img/globe-posteffect-enable.png "Enable")

Note that when postEffect is enable, [temporalSuperSampling](option-gl.globe.md#temporalSuperSampling) is enable by default. After the picture is still, the picture will continue to be enhanced, including anti-aliasing, depth of field, SSAO, shadows, etc. Native path: postEffect. Native declaration: Object. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{realisticMaterial}{The configuration item of the realistic material is valid when [shading](option-gl.globe.md#shading) is `'realistic'`. Native path: realisticMaterial. Native declaration: Object. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{right}{Distance between component and the right side of the container.

`right` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`.

Adaptive by default. Native path: right. Native declaration: string|number. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{shading}{The coloring effect of 3D graphics in globe. The following three coloring methods are supported in echarts-gl:

*   `'color'` Only display colors, not affected by other factors such as lighting.

*   `'lambert'` Through the classic \eqn{\backslash}[lambert\eqn{\backslash}] coloring, can express the light and dark that the light shows.

*   `'realistic'` Realistic rendering, combined with [light.ambientCubemap](option-gl.globe.md#light.ambientCubemap) and [postEffect](option-gl.globe.md#postEffect), can improve the quality and texture of the display. \eqn{\backslash}[Physical Based Rendering (PBR)\eqn{\backslash}] ([https://www.marmoset.co/posts/physically-based-rendering-and-you-can-too/](https://www.marmoset.co/posts/physically-based-rendering-and-you-can-too/)) is used in ECharts GL to represent realistic materials.


Here are the differences between different coloring effects.

![](../../documents/asset/gl/img/globe-shading-color.png) ![](../../documents/asset/gl/img/globe-shading-lambert.png) ![](../../documents/asset/gl/img/globe-shading-realistic.png) Native path: shading. Native declaration: string. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{show}{Whether to show the globe component. Native path: show. Native declaration: boolean. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{temporalSuperSampling}{Temporal supersampling. After opening [postEffect](option-gl.globe.md#postEffect), WebGL's default MSAA (MultiSampling Anti-Aliasing) will not work, so we need to solve the problem of sampling.

Temporal supersampling is an anti-aliasing method. After the picture is still, it will continue to sample multiple times and taken at several instances inside the pixel and an average color value is calculated, thus achieving anti-aliasing effect. And in this process, ECharts-gl also progressively enhances some of the effects in [postEffect](option-gl.globe.md#postEffect) that require sampled guarantees. For example [SSAO](option-gl.globe.md#postEffect.SSAO), [Depth of Field](option-gl.globe.md#postEffect.depthOfField), and shadow.

The following is the difference between not opening `temporalSuperSampling` and opening `temporalSuperSampling`.

![](../../documents/asset/gl/img/surface-no-taa.png "No AA") ![](../../documents/asset/gl/img/surface-taa.png "AA") Native path: temporalSuperSampling. Native declaration: Object. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{top}{Distance between component and the top side of the container.

`top` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`; and it can also be `'top'`, `'middle'`, or `'bottom'`.

If the `top` value is set to be `'top'`, `'middle'`, or `'bottom'`, then the component will be aligned automatically based on position. Native path: top. Native declaration: string|number. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{viewControl}{`viewControl` is used for mouse rotation, zooming, and other perspective control. Native path: viewControl. Native declaration: Object. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{width}{The width of the view of the component. Native path: width. Native declaration: string|number. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{zlevel}{The layer in which the component is located.

`zlevel` is used to make layers with Canvas. Graphical elements with different `zlevel` values will be placed in different Canvases, which is a common optimization technique. We can put those frequently changed elements (like those with animations) to a separate `zlevel`. Notice that too many Canvases will increase memory cost, and should be used carefully on mobile phones to avoid the crash.

Canvases with bigger `zlevel` will be placed on Canvases with smaller `zlevel`.

**Note:** The layers of the components in echarts-gl need to be separated from the layers of the components in echarts. The same `zlevel` cannot be used for both WebGL and Canvas drawing at the same time. Native path: zlevel. Native declaration: number. Applicable native nodes: GlobeOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
