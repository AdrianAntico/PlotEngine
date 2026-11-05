\name{realisticMaterial}
\alias{realisticMaterial}
\title{realisticMaterial native ECharts configuration}
\description{Typed configuration for PlotEngineField\_realisticMaterial. Omission inherits existing values; explicit NULL clears a value.}
\usage{realisticMaterial(`detailTexture` = .pe_missing, `metalness` = .pe_missing, `metalnessAdjust` = .pe_missing, `normalTexture` = .pe_missing, `roughness` = .pe_missing, `roughnessAdjust` = .pe_missing, `textureOffset` = .pe_missing, `textureTiling` = .pe_missing)}
\arguments{
\item{detailTexture}{The texture map of the material detail. Native path: detailTexture. Native declaration: string|HTMLImageElement|HTMLCanvasElement. Applicable native nodes: Mapbox3DOption.realisticMaterial, componentShadingMixinOption.realisticMaterial. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{metalness}{The `metalness` attribute is used to indicate whether the material is metal or non-metal, `0` is non-metallic, `1` is metal, and the middle value is between the two. Usually set to `0` and `1` to meet most of the scenes.

The picture below show the difference between \eqn{\backslash}`metal' and '0' in [globe](option-gl.globe.md).

![](../../documents/asset/gl/img/globe-metal.png) ![](../../documents/asset/gl/img/globe-non-metal.png)

As with [roughness](option-gl.mapbox3D.md#realisticMaterial.roughness) you can set `metalness` directly to the metal texture. Native path: metalness. Native declaration: number|string|HTMLImageElement|HTMLCanvasElement. Applicable native nodes: Mapbox3DOption.realisticMaterial, componentShadingMixinOption.realisticMaterial. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{metalnessAdjust}{Metalness adjustment is useful when using metalness maps. The overall metallicity of the texture can be adjusted. The default is `0.5`, `0` is non-metal, `1` is metal. Native path: metalnessAdjust. Native declaration: number. Applicable native nodes: Mapbox3DOption.realisticMaterial, componentShadingMixinOption.realisticMaterial. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{normalTexture}{Normal map of material details.

Using normal maps, you can still display rich shades of detail on the surface of the object with fewer vertices. Native path: normalTexture. Native declaration: string|HTMLImageElement|HTMLCanvasElement. Applicable native nodes: Mapbox3DOption.realisticMaterial, componentShadingMixinOption.realisticMaterial. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{roughness}{The `roughness` attribute is used to indicate the roughness of the material, `0` is completely smooth, `1` is completely rough, and the middle value is between the two.

The following images show the effect of `roughness` in [`globe`](option-gl.globe.md) `0.2` (smooth) and `0.8` (rough).

![](../../documents/asset/gl/img/globe-gloss.png) ![](../../documents/asset/gl/img/globe-rough.png)

When you want to express more complex materials. You can set `roughness` directly to the texture that stores the roughness with each pixel as follows.

![](../../documents/asset/gl/img/roughness.png)

The more white the color in the texture, the larger the value and the rougher it is. You can get texture resources of different materials from resource websites such as \eqn{\backslash}[[http://freepbr.com/\eqn{\backslash}]](http://freepbr.com/]) ([http://freepbr.com/)](http://freepbr.com/\eqn{\backslash})). You can also generate it yourself using other tools. Native path: roughness. Native declaration: number|string|HTMLImageElement|HTMLCanvasElement. Applicable native nodes: Mapbox3DOption.realisticMaterial, componentShadingMixinOption.realisticMaterial. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{roughnessAdjust}{Roughness adjustment is useful when using roughness map. The overall roughness of the texture can be adjusted. The default is `0.5`, `0` is completely smooth, `1` is completely rough. Native path: roughnessAdjust. Native declaration: number. Applicable native nodes: Mapbox3DOption.realisticMaterial, componentShadingMixinOption.realisticMaterial. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{textureOffset}{The displacement of the texture detail texture. Native path: textureOffset. Native declaration: number. Applicable native nodes: Mapbox3DOption.realisticMaterial, componentShadingMixinOption.realisticMaterial. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{textureTiling}{Tiles the texture map of the material detail. The default is `1`, which means that the stretch is filled. When greater than `1`, the number indicates how many times the texture is tiled.

**Note:** The use of tiling requires the `detail texture` height and width to be 2 to the power of n. For example, 512x512, if it is a 200x200 texture, you cannot use tiling. Native path: textureTiling. Native declaration: number. Applicable native nodes: Mapbox3DOption.realisticMaterial, componentShadingMixinOption.realisticMaterial. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
