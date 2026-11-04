\name{Map3DSeriesStyle}
\alias{Map3DSeriesStyle}
\title{Map3DSeriesStyle native ECharts configuration}
\description{Typed configuration for Map3DSeriesOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{Map3DSeriesStyle(`animation` = .pe_missing, `animationDelay` = .pe_missing, `animationDelayUpdate` = .pe_missing, `animationDuration` = .pe_missing, `animationDurationUpdate` = .pe_missing, `animationEasing` = .pe_missing, `animationEasingUpdate` = .pe_missing, `animationThreshold` = .pe_missing, `blendMode` = .pe_missing, `blur` = .pe_missing, `bottom` = .pe_missing, `boxDepth` = .pe_missing, `boxHeight` = .pe_missing, `boxWidth` = .pe_missing, `color` = .pe_missing, `colorBy` = .pe_missing, `colorLayer` = .pe_missing, `colorMaterial` = .pe_missing, `coord` = .pe_missing, `coordinateSystem` = .pe_missing, `coordinateSystemUsage` = .pe_missing, `cursor` = .pe_missing, `data` = .pe_missing, `dataGroupId` = .pe_missing, `emphasis` = .pe_missing, `environment` = .pe_missing, `groundPlane` = .pe_missing, `hatchingMaterial` = .pe_missing, `height` = .pe_missing, `hoverLayerThreshold` = .pe_missing, `id` = .pe_missing, `instancing` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `labelLayout` = .pe_missing, `labelLine` = .pe_missing, `lambertMaterial` = .pe_missing, `left` = .pe_missing, `legendHoverLink` = .pe_missing, `light` = .pe_missing, `mainType` = .pe_missing, `map` = .pe_missing, `name` = .pe_missing, `postEffect` = .pe_missing, `progressive` = .pe_missing, `progressiveChunkMode` = .pe_missing, `progressiveThreshold` = .pe_missing, `realisticMaterial` = .pe_missing, `regionHeight` = .pe_missing, `right` = .pe_missing, `select` = .pe_missing, `selectedMap` = .pe_missing, `selectedMode` = .pe_missing, `seriesLayoutBy` = .pe_missing, `shading` = .pe_missing, `silent` = .pe_missing, `stateAnimation` = .pe_missing, `temporalSuperSampling` = .pe_missing, `top` = .pe_missing, `type` = .pe_missing, `universalTransition` = .pe_missing, `viewControl` = .pe_missing, `width` = .pe_missing, `z` = .pe_missing, `zlevel` = .pe_missing)}
\arguments{
\item{animation}{If enable animation Native path: animation. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelay}{Delay of initialize animation Can be a callback to specify duration of each element Native path: animationDelay. Native declaration: (number) | (AnimationDelayCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelayUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDelayUpdate. Native declaration: (number) | (AnimationDelayCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDuration}{Duration of initialize animation. Can be a callback to specify duration of each element Native path: animationDuration. Native declaration: (number) | (AnimationDurationCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDurationUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDurationUpdate. Native declaration: (number) | (AnimationDurationCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasing}{Easing of initialize animation Native path: animationEasing. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasingUpdate}{Easing of data update animation. Native path: animationEasingUpdate. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationThreshold}{Disable animation when the number of elements exceeds the threshold Native path: animationThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blendMode}{Controls the native blend mode setting of Map3DSeriesOption. Native path: blendMode. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blur}{Blur states. Native path: blur. Native declaration: (unknown) & (any). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{bottom}{Distance between component and the bottom side of the container.

`bottom` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`.

Adaptive by default. Native path: bottom. Native declaration: string|number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{boxDepth}{3D map depth in a 3D scene.

The component depth defaults to automatic, ensuring that the scale of the 3D component is the same as the ratio of the input GeoJSON. Native path: boxDepth. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{boxHeight}{3D map height in a 3D scene.

Component height. This height contains the height of the bar and scatter on a 3D map. Native path: boxHeight. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{boxWidth}{3D map width in a 3D scene. With [viewControl.distance](option-gl.series-map3D.md#viewControl.distance) you can get the most appropriate display size.

The following image is a schematic diagram of `boxWidth`, `boxHeight`, `boxDepth`, `regionHeight` in 3D map.

![](../../documents/asset/gl/img/geo-size.png) Native path: boxWidth. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{color}{Controls the native color setting of Map3DSeriesOption. Native path: color. Native declaration: (ZRColor) | (ZRColor[]). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorBy}{Controls the native color by setting of Map3DSeriesOption. Native path: colorBy. Native declaration: ColorBy. Literal alternatives: \{"string": ["series", "data"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorLayer}{Controls the native color layer setting of Map3DSeriesOption. Native path: colorLayer. Native declaration: ZRColor[][]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorMaterial}{The color material related configuration item is valid when [shading](option-gl.series-map3D.md#shading) is `'color'`. Native path: colorMaterial. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coord}{Controls the native coord setting of Map3DSeriesOption. Native path: coord. Native declaration: CoordinateSystemDataCoord. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystem}{Controls the native coordinate system setting of Map3DSeriesOption. Native path: coordinateSystem. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystemUsage}{Controls the native coordinate system usage setting of Map3DSeriesOption. Native path: coordinateSystemUsage. Native declaration: CoordinateSystemUsageOption. Literal alternatives: \{"string": ["data", "box"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{cursor}{Cursor when mouse on the elements Native path: cursor. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{data}{The setting of the map area. Native path: data. Native declaration: Array. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{dataGroupId}{groupId of data. can be used for doing drilldown / up animation It will be ignored if: - groupId is specified in each data - encode.itemGroupId is given. Native path: dataGroupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Graphic and label styles when mouse hover is highlighted. Native path: emphasis. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{environment}{Environment map. Support for solid colors, gradual colors, URL of panoramic texture. The default is `'auto'`, which is used as the environment texture when [light.ambientCubemap.texture](option-gl.series-map3D.md#light.ambientCubemap.texture) is configured. Otherwise, the environment texture is not displayed.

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

``` Native path: environment. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{groundPlane}{The ground allows the entire assembly to be “placed” to make the entire scene look more realistic.

`groundPlane` supports setting up separate `realisticMaterial`, `colorMaterial`, `lambertMaterial` and other materials. If not set, the material parameters of the component are taken by default. Native path: groundPlane. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{hatchingMaterial}{Controls the native hatching material setting of Map3DSeriesOption. Native path: hatchingMaterial. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{height}{The height of the view of the component. Native path: height. Native declaration: string|number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{hoverLayerThreshold}{Controls the native hover layer threshold setting of Map3DSeriesOption. Native path: hoverLayerThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of Map3DSeriesOption. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{instancing}{`instancing` will merge all the [geometry](http://geojson.org/geojson-spec.html#geometry-objects) in GeoJSON into one. When GeoJSON has a lot of (thousands) [geometry](http://geojson.org/geojson-spec.html#geometry-objects), it can effectively improve drawing efficiency. Native path: instancing. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Visual properties of 3D graphics in 3D map, including color, transparency, strokes, etc. Native path: itemStyle. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{The setting of the label. Native path: label. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{labelLayout}{Overall label layout option in label layout stage. Native path: labelLayout. Native declaration: (LabelLayoutOption) | (LabelLayoutOptionCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{labelLine}{Controls the native label line setting of Map3DSeriesOption. Native path: labelLine. Native declaration: LabelLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lambertMaterial}{The configuration item of the lambert material is valid when [shading](option-gl.series-map3D.md#shading) is `'lambert'`. Native path: lambertMaterial. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{left}{Distance between component and the left side of the container.

`left` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`; and it can also be `'left'`, `'center'`, or `'right'`.

If the `left` value is set to be `'left'`, `'center'`, or `'right'`, then the component will be aligned automatically based on position. Native path: left. Native declaration: string|number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{legendHoverLink}{Controls the native legend hover link setting of Map3DSeriesOption. Native path: legendHoverLink. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{light}{Light related settings. Invalid when [shading](option-gl.series-map3D.md#shading) is 'color'.

The lighting settings affect the components and all the charts on the component's coordinate system.

A reasonable lighting setting can make the brightness and darkness of the whole scene richer and more layered. Native path: light. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{mainType}{Controls the native main type setting of Map3DSeriesOption. Native path: mainType. Native declaration: 'series'. Literal alternatives: \{"string": ["series"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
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

ECharts uses the data in \eqn{\backslash}[geoJSON\eqn{\backslash}] ([http://geojson.org/](http://geojson.org/)) format as the outline of the map. In addition, you can also obtain data in \eqn{\backslash}[geoJSON\eqn{\backslash}] ([http://geojson.org/](http://geojson.org/)) format of the map by other means and register it in ECharts. Native path: map. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Series name used for displaying in [tooltip](https://echarts.apache.org/zh/option.html#tooltip) and filtering with [legend](https://echarts.apache.org/zh/option.html#legend), or updating data and configuration with `setOption`. Native path: name. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{postEffect}{Post-processing effects related configuration. It can add effects such as highlights, depth of field, screen space ambient occlusion (SSAO), toning to the picture. And it can make the whole picture more textured.

The following are the differences between closing `postEffect` and opening `postEffect`.

![](../../documents/asset/gl/img/globe-posteffect-disable.png "Disable") ![](../../documents/asset/gl/img/globe-posteffect-enable.png "Enable")

Note that when postEffect is enable, [temporalSuperSampling](option-gl.series-map3D.md#temporalSuperSampling) is enable by default. After the picture is still, the picture will continue to be enhanced, including anti-aliasing, depth of field, SSAO, shadows, etc. Native path: postEffect. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressive}{Configurations about progressive rendering Native path: progressive. Native declaration: (number) | (false). Literal alternatives: \{"boolean": [false]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressiveChunkMode}{Controls the native progressive chunk mode setting of Map3DSeriesOption. Native path: progressiveChunkMode. Native declaration: 'mod'. Literal alternatives: \{"string": ["mod"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressiveThreshold}{Controls the native progressive threshold setting of Map3DSeriesOption. Native path: progressiveThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{realisticMaterial}{The configuration item of the realistic material is valid when [shading](option-gl.series-map3D.md#shading) is `'realistic'`. Native path: realisticMaterial. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{regionHeight}{The height of each area of the 3D map. This height is the height of the model, less than [boxHeight](option-gl.series-map3D.md#boxHeight). `boxHeight - regionHeight` will be used for the display of 3D bar, 3D scatter, and etc. Native path: regionHeight. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{right}{Distance between component and the right side of the container.

`right` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`.

Adaptive by default. Native path: right. Native declaration: string|number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (unknown) & (any) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selectedMap}{Map of selected data key is name or index of data. Native path: selectedMap. Native declaration: (Dictionary<boolean>) | ('all'). Literal alternatives: \{"string": ["all"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selectedMode}{Controls the native selected mode setting of Map3DSeriesOption. Native path: selectedMode. Native declaration: ('single') | ('multiple') | ('series') | (boolean). Literal alternatives: \{"string": ["single", "multiple", "series"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{seriesLayoutBy}{When dataset is used, seriesLayoutBy specifies whether the column or the row of dataset is mapped to the series namely, the series is "layout" on columns or rows @default 'column' Native path: seriesLayoutBy. Native declaration: ('column') | ('row'). Literal alternatives: \{"string": ["column", "row"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{shading}{The coloring effect of 3D graphics in 3D map. The following three coloring methods are supported in echarts-gl:

*   `'color'` Only display colors, not affected by other factors such as lighting.

*   `'lambert'` Through the classic \eqn{\backslash}[lambert\eqn{\backslash}] coloring, can express the light and dark that the light shows.

*   `'realistic'` Realistic rendering, combined with [light.ambientCubemap](option-gl.globe.md#light.ambientCubemap) and [postEffect](option-gl.globe.md#postEffect), can improve the quality and texture of the display. \eqn{\backslash}[Physical Based Rendering (PBR)\eqn{\backslash}] ([https://www.marmoset.co/posts/physically-based-rendering-and-you-can-too/](https://www.marmoset.co/posts/physically-based-rendering-and-you-can-too/)) is used in ECharts GL to represent realistic materials. Native path: shading. Native declaration: 'color' | 'lambert' | 'realistic' | 'hatching'. Literal alternatives: \{"string": ["color", "lambert", "realistic", "hatching"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{silent}{Controls the native silent setting of Map3DSeriesOption. Native path: silent. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stateAnimation}{Animation config for state transition. Native path: stateAnimation. Native declaration: AnimationOption$1. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{temporalSuperSampling}{Temporal supersampling. After opening [postEffect](option-gl.series-map3D.md#postEffect), WebGL's default MSAA (MultiSampling Anti-Aliasing) will not work, so we need to solve the problem of sampling.

Temporal supersampling is an anti-aliasing method. After the picture is still, it will continue to sample multiple times and taken at several instances inside the pixel and an average color value is calculated, thus achieving anti-aliasing effect. And in this process, ECharts-gl also progressively enhances some of the effects in [postEffect](option-gl.series-map3D.md#postEffect) that require sampled guarantees. For example [SSAO](option-gl.series-map3D.md#postEffect.SSAO), [Depth of Field](option-gl.series-map3D.md#postEffect.depthOfField), and shadow.

The following is the difference between not opening `temporalSuperSampling` and opening `temporalSuperSampling`.

![](../../documents/asset/gl/img/surface-no-taa.png "No AA") ![](../../documents/asset/gl/img/surface-taa.png "AA") Native path: temporalSuperSampling. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{top}{Distance between component and the top side of the container.

`top` value can be instant pixel value like `20`; it can also be a percentage value relative to container width like `'20\%'`; and it can also be `'top'`, `'middle'`, or `'bottom'`.

If the `top` value is set to be `'top'`, `'middle'`, or `'bottom'`, then the component will be aligned automatically based on position. Native path: top. Native declaration: string|number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of Map3DSeriesOption. Native path: type. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{universalTransition}{If enabled universal transition cross series. @example universalTransition: true universalTransition: \{ enabled: true \} Native path: universalTransition. Native declaration: (boolean) | (UniversalTransitionOption). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{viewControl}{`viewControl` is used for mouse rotation, zooming, and other perspective control. Native path: viewControl. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{width}{The width of the view of the component. Native path: width. Native declaration: string|number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z}{Controls the native z setting of Map3DSeriesOption. Native path: z. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zlevel}{The layer in which the component is located.

`zlevel` is used to make layers with Canvas. Graphical elements with different `zlevel` values will be placed in different Canvases, which is a common optimization technique. We can put those frequently changed elements (like those with animations) to a separate `zlevel`. Notice that too many Canvases will increase memory cost, and should be used carefully on mobile phones to avoid the crash.

Canvases with bigger `zlevel` will be placed on Canvases with smaller `zlevel`.

**Note:** The layers of the components in echarts-gl need to be separated from the layers of the components in echarts. The same `zlevel` cannot be used for both WebGL and Canvas drawing at the same time. Native path: zlevel. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
