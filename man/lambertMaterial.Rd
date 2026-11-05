\name{lambertMaterial}
\alias{lambertMaterial}
\title{lambertMaterial native ECharts configuration}
\description{Typed configuration for PlotEngineField\_lambertMaterial. Omission inherits existing values; explicit NULL clears a value.}
\usage{lambertMaterial(`detailTexture` = .pe_missing, `textureOffset` = .pe_missing, `textureTiling` = .pe_missing)}
\arguments{
\item{detailTexture}{The texture map of the material detail. Native path: detailTexture. Native declaration: string|HTMLImageElement|HTMLCanvasElement. Applicable native nodes: Mapbox3DOption.lambertMaterial, componentShadingMixinOption.lambertMaterial. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{textureOffset}{The displacement of the texture detail texture. Native path: textureOffset. Native declaration: number. Applicable native nodes: Mapbox3DOption.lambertMaterial, componentShadingMixinOption.lambertMaterial. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{textureTiling}{Tiles the texture map of the material detail. The default is `1`, which means that the stretch is filled. When greater than `1`, the number indicates how many times the texture is tiled.

**Note:** The use of tiling requires the `detail texture` height and width to be 2 to the power of n. For example, 512x512, if it is a 200x200 texture, you cannot use tiling. Native path: textureTiling. Native declaration: number. Applicable native nodes: Mapbox3DOption.lambertMaterial, componentShadingMixinOption.lambertMaterial. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
