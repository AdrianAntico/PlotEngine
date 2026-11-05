\name{geo3D}
\alias{geo3D}
\title{geo3D native ECharts configuration}
\description{Typed configuration for PlotEngineField\_geo3D. Omission inherits existing values; explicit NULL clears a value.}
\usage{geo3D(`bottom` = .pe_missing, `boxDepth` = .pe_missing, `boxHeight` = .pe_missing, `boxWidth` = .pe_missing, `colorMaterial` = .pe_missing, `emphasis` = .pe_missing, `environment` = .pe_missing, `groundPlane` = .pe_missing, `hatchingMaterial` = .pe_missing, `height` = .pe_missing, `instancing` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `lambertMaterial` = .pe_missing, `left` = .pe_missing, `light` = .pe_missing, `map` = .pe_missing, `postEffect` = .pe_missing, `realisticMaterial` = .pe_missing, `regionHeight` = .pe_missing, `regions` = .pe_missing, `right` = .pe_missing, `shading` = .pe_missing, `show` = .pe_missing, `temporalSuperSampling` = .pe_missing, `top` = .pe_missing, `viewControl` = .pe_missing, `width` = .pe_missing, `zlevel` = .pe_missing)}
\arguments{
\item{bottom}{Distance between component and the bottom side of the container.

`bottom` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`.

Adaptive by default. Native path: bottom. Native declaration: string|number. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{boxDepth}{A 3D geographic coordinate system component depth in a 3D scene.

The component depth defaults to automatic, ensuring that the scale of the 3D component is the same as the ratio of the input GeoJSON. Native path: boxDepth. Native declaration: number. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{boxHeight}{A 3D geographic coordinate system component height in a 3D scene.

Component height. This height contains the height of the bar and scatter on a 3D map. Native path: boxHeight. Native declaration: number. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{boxWidth}{A 3D geographic coordinate system component width in a 3D scene. With [viewControl.distance](option-gl.geo3D.md#viewControl.distance) you can get the most appropriate display size.

The following image is a schematic diagram of `boxWidth`, `boxHeight`, `boxDepth`, `regionHeight` in A 3D geographic coordinate system component.

![](../../documents/asset/gl/img/geo-size.png) Native path: boxWidth. Native declaration: number. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{colorMaterial}{The color material related configuration item is valid when [shading](option-gl.geo3D.md#shading) is `'color'`. Native path: colorMaterial. Native declaration: Object. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{emphasis}{Graphic and label styles when mouse hover is highlighted. Native path: emphasis. Native declaration: Object. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{environment}{Environment map. Support for solid colors, gradual colors, URL of panoramic texture. The default is `'auto'`, which is used as the environment texture when [light.ambientCubemap.texture](option-gl.geo3D.md#light.ambientCubemap.texture) is configured. Otherwise, the environment texture is not displayed.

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

``` Native path: environment. Native declaration: string. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{groundPlane}{The ground allows the entire assembly to be “placed” to make the entire scene look more realistic.

`groundPlane` supports setting up separate `realisticMaterial`, `colorMaterial`, `lambertMaterial` and other materials. If not set, the material parameters of the component are taken by default. Native path: groundPlane. Native declaration: Object. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{hatchingMaterial}{Controls the native hatching material setting of PlotEngineField_geo3D. Native path: hatchingMaterial. Native declaration: Typed nested option, target selector, or native open value as declared.. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{height}{The height of the view of the component. Native path: height. Native declaration: string|number. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{instancing}{`instancing` will merge all the [geometry](http://geojson.org/geojson-spec.html#geometry-objects) in GeoJSON into one. When GeoJSON has a lot of (thousands) [geometry](http://geojson.org/geojson-spec.html#geometry-objects), it can effectively improve drawing efficiency. Native path: instancing. Native declaration: boolean. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Visual properties of 3D graphics in A 3D geographic coordinate system component, including color, transparency, strokes, etc. Native path: itemStyle. Native declaration: Object. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{label}{The setting of the label. Native path: label. Native declaration: Object. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{lambertMaterial}{The configuration item of the lambert material is valid when [shading](option-gl.geo3D.md#shading) is `'lambert'`. Native path: lambertMaterial. Native declaration: Object. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{left}{Distance between component and the left side of the container.

`left` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`; and it can also be `'left'`, `'center'`, or `'right'`.

If the `left` value is set to be `'left'`, `'center'`, or `'right'`, then the component will be aligned automatically based on position. Native path: left. Native declaration: string|number. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{light}{Light related settings. Invalid when [shading](option-gl.geo3D.md#shading) is 'color'.

The lighting settings affect the components and all the charts on the component's coordinate system.

A reasonable lighting setting can make the brightness and darkness of the whole scene richer and more layered. Native path: light. Native declaration: Object. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{map}{The map type. The map type used in ECharts-gl is the same as the [geo](https://echarts.apache.org/en/option.html#geo.map) component.

EChart provides map data in two formats. One is the JS file that can be imported directly through the script tag. After it is introduced, the map name and data will be automatically registered. Another is the JSON file that needs to be registered manually after loaded asynchronously by AJAX.

Here are two types of use examples:

**JavaScript Introduction Example**

```
<script src="echarts.js"></script>
<script src="map/js/china.js"></script>
<script>
var chart = echarts.init(document.getElementById('main'));
chart.setOption(\{
    series: [\{
        type: 'map',
        map: 'china'
    \}]
\});
</script>
```

**JSON Introduction Example**

```
$.get('map/json/china.json', function (chinaJson) \{
    echarts.registerMap('china', chinaJson);
    var chart = echarts.init(document.getElementById('main'));
    chart.setOption(\{
        series: [\{
            type: 'map',
            map: 'china'
        \}]
    \});
\});
```

ECharts uses the data in \eqn{\backslash}[geoJSON\eqn{\backslash}] ([http://geojson.org/](http://geojson.org/)) format as the outline of the map. In addition, you can also obtain data in \eqn{\backslash}[geoJSON\eqn{\backslash}] ([http://geojson.org/](http://geojson.org/)) format of the map by other means and register it in ECharts. Native path: map. Native declaration: string. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{postEffect}{Post-processing effects related configuration. It can add effects such as highlights, depth of field, screen space ambient occlusion (SSAO), toning to the picture. And it can make the whole picture more textured.

The following are the differences between closing `postEffect` and opening `postEffect`.

![](../../documents/asset/gl/img/globe-posteffect-disable.png "Disable") ![](../../documents/asset/gl/img/globe-posteffect-enable.png "Enable")

Note that when postEffect is enable, [temporalSuperSampling](option-gl.geo3D.md#temporalSuperSampling) is enable by default. After the picture is still, the picture will continue to be enhanced, including anti-aliasing, depth of field, SSAO, shadows, etc. Native path: postEffect. Native declaration: Object. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{realisticMaterial}{The configuration item of the realistic material is valid when [shading](option-gl.geo3D.md#shading) is `'realistic'`. Native path: realisticMaterial. Native declaration: Object. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{regionHeight}{The height of each area of the 3D map. This height is the height of the model, less than [boxHeight](option-gl.geo3D.md#boxHeight). `boxHeight - regionHeight` will be used for the display of 3D bar, 3D scatter, and etc. Native path: regionHeight. Native declaration: number. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{regions}{The setting of the map area. Native path: regions. Native declaration: Array. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{right}{Distance between component and the right side of the container.

`right` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`.

Adaptive by default. Native path: right. Native declaration: string|number. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{shading}{The coloring effect of 3D graphics in A 3D geographic coordinate system component. The following three coloring methods are supported in echarts-gl:

*   `'color'` Only display colors, not affected by other factors such as lighting.

*   `'lambert'` Through the classic \eqn{\backslash}[lambert\eqn{\backslash}] coloring, can express the light and dark that the light shows.

*   `'realistic'` Realistic rendering, combined with [light.ambientCubemap](option-gl.globe.md#light.ambientCubemap) and [postEffect](option-gl.globe.md#postEffect), can improve the quality and texture of the display. \eqn{\backslash}[Physical Based Rendering (PBR)\eqn{\backslash}] ([https://www.marmoset.co/posts/physically-based-rendering-and-you-can-too/](https://www.marmoset.co/posts/physically-based-rendering-and-you-can-too/)) is used in ECharts GL to represent realistic materials. Native path: shading. Native declaration: 'color' | 'lambert' | 'realistic' | 'hatching'. Literal alternatives: \{"string": ["color", "lambert", "realistic", "hatching"]\}. Other declared type alternatives remain available. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{show}{Whether to display 3D geographic coordinate system components. Native path: show. Native declaration: boolean. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{temporalSuperSampling}{Temporal supersampling. After opening [postEffect](option-gl.geo3D.md#postEffect), WebGL's default MSAA (MultiSampling Anti-Aliasing) will not work, so we need to solve the problem of sampling.

Temporal supersampling is an anti-aliasing method. After the picture is still, it will continue to sample multiple times and taken at several instances inside the pixel and an average color value is calculated, thus achieving anti-aliasing effect. And in this process, ECharts-gl also progressively enhances some of the effects in [postEffect](option-gl.geo3D.md#postEffect) that require sampled guarantees. For example [SSAO](option-gl.geo3D.md#postEffect.SSAO), [Depth of Field](option-gl.geo3D.md#postEffect.depthOfField), and shadow.

The following is the difference between not opening `temporalSuperSampling` and opening `temporalSuperSampling`.

![](../../documents/asset/gl/img/surface-no-taa.png "No AA") ![](../../documents/asset/gl/img/surface-taa.png "AA") Native path: temporalSuperSampling. Native declaration: Object. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{top}{Distance between component and the top side of the container.

`top` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`; and it can also be `'top'`, `'middle'`, or `'bottom'`.

If the `top` value is set to be `'top'`, `'middle'`, or `'bottom'`, then the component will be aligned automatically based on position. Native path: top. Native declaration: string|number. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{viewControl}{`viewControl` is used for mouse rotation, zooming, and other perspective control. Native path: viewControl. Native declaration: Object. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{width}{The width of the view of the component. Native path: width. Native declaration: string|number. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{zlevel}{The layer in which the component is located.

`zlevel` is used to make layers with Canvas. Graphical elements with different `zlevel` values will be placed in different Canvases, which is a common optimization technique. We can put those frequently changed elements (like those with animations) to a separate `zlevel`. Notice that too many Canvases will increase memory cost, and should be used carefully on mobile phones to avoid the crash.

Canvases with bigger `zlevel` will be placed on Canvases with smaller `zlevel`.

**Note:** The layers of the components in echarts-gl need to be separated from the layers of the components in echarts. The same `zlevel` cannot be used for both WebGL and Canvas drawing at the same time. Native path: zlevel. Native declaration: number. Applicable native nodes: Geo3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
