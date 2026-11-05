\name{layers}
\alias{layers}
\title{layers native ECharts configuration}
\description{Typed configuration for PlotEngineField\_layers. Omission inherits existing values; explicit NULL clears a value.}
\usage{layers(`blendTo` = .pe_missing, `distance` = .pe_missing, `intensity` = .pe_missing, `name` = .pe_missing, `shading` = .pe_missing, `show` = .pe_missing, `texture` = .pe_missing, `type` = .pe_missing)}
\arguments{
\item{blendTo}{When [type](option-gl.globe.md#layers.type) is `'blend'` is valid .

Optional：

*   `albedo` is mixed to albedo, affected by lighting.

*   `emission` is mixed to self-illuminating, unaffected by light. Native path: blendTo. Native declaration: string. Applicable native nodes: GlobeOption.layers. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{distance}{The distance from the overlay to the surface of the globe.

Valid when [type](option-gl.globe.md#layers.type) is `'overlay'`. Native path: distance. Native declaration: number. Applicable native nodes: GlobeOption.layers. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{intensity}{The intensity of the mixture. Native path: intensity. Native declaration: number. Applicable native nodes: GlobeOption.layers. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{name}{The name of the layer. When setting the properties of the layer with setOption, you can use the name to identify the layer that needs to be updated.

```
chart.setOption(\{
    globe: \{
        layer: [\{
            // Update the texture of the layer named 'cloud'
            name: 'cloud',
            texture: 'cloud.png'
        \}]
    \}
\});
``` Native path: name. Native declaration: string. Applicable native nodes: GlobeOption.layers. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{shading}{The coloring effect of the overlay is the same as [globe.shading](option-gl.globe.md#shading), which supports `'color'`, `'lambert'`, `'realistic'`

Valid when [type](globe.layers.type) is `'overlay'`. Native path: shading. Native declaration: string. Applicable native nodes: GlobeOption.layers. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{show}{Whether to show this layer. Native path: show. Native declaration: boolean. Applicable native nodes: GlobeOption.layers. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{texture}{The texture of the globe. Support for the string of image paths, images object or Canvas objects.

It also supports to use an echarts example as a texture directly, in which case mouse actions on Earth will be linked to the echarts instance used on the texture. Native path: texture. Native declaration: string|HTMLImageElement|HTMLCanvasElement|EChartsInstance. Applicable native nodes: GlobeOption.layers. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{type}{Layper type, Optional：

*   `'overlay'`

The overlay on the ground surface can be used to display clouds and the like.

*   `'blend'`

Mix with [baseTexture](option-gl.globe.md#baseTexture). Native path: type. Native declaration: string. Applicable native nodes: GlobeOption.layers. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
