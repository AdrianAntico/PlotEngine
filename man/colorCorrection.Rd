\name{colorCorrection}
\alias{colorCorrection}
\title{colorCorrection native ECharts configuration}
\description{Typed configuration for PlotEngineField\_colorCorrection. Omission inherits existing values; explicit NULL clears a value.}
\usage{colorCorrection(`brightness` = .pe_missing, `contrast` = .pe_missing, `enable` = .pe_missing, `exposure` = .pe_missing, `saturation` = .pe_missing, `lookupTexture` = .pe_missing)}
\arguments{
\item{brightness}{Controls the native brightness setting of PlotEngineField_colorCorrection. Native path: brightness. Native declaration: number. Applicable native nodes: LinesGLSeriesOption.postEffect.colorCorrection, ScatterGLSeriesOption.postEffect.colorCorrection, componentPostEffectMixinOption.postEffect.colorCorrection. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{contrast}{Controls the native contrast setting of PlotEngineField_colorCorrection. Native path: contrast. Native declaration: number. Applicable native nodes: LinesGLSeriesOption.postEffect.colorCorrection, ScatterGLSeriesOption.postEffect.colorCorrection, componentPostEffectMixinOption.postEffect.colorCorrection. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{enable}{Controls the native enable setting of PlotEngineField_colorCorrection. Native path: enable. Native declaration: boolean. Applicable native nodes: LinesGLSeriesOption.postEffect.colorCorrection, ScatterGLSeriesOption.postEffect.colorCorrection, componentPostEffectMixinOption.postEffect.colorCorrection. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{exposure}{Controls the native exposure setting of PlotEngineField_colorCorrection. Native path: exposure. Native declaration: number. Applicable native nodes: LinesGLSeriesOption.postEffect.colorCorrection, ScatterGLSeriesOption.postEffect.colorCorrection, componentPostEffectMixinOption.postEffect.colorCorrection. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{saturation}{Controls the native saturation setting of PlotEngineField_colorCorrection. Native path: saturation. Native declaration: number. Applicable native nodes: LinesGLSeriesOption.postEffect.colorCorrection, ScatterGLSeriesOption.postEffect.colorCorrection, componentPostEffectMixinOption.postEffect.colorCorrection. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{lookupTexture}{Color correction lookup texture, recommended.

The color correction lookup texture is a texture image like the one below.

![](../../documents/asset/gl/img/lookup.png)

This is the basic lookup texture image that you can use directly. To adjust the color of the scene to the effect you want, you can take a screenshot of the scene and adjust the color to the desired effect in image processing software such as Photoshop. Then apply the same adjustment to the image of the lookup texture above.

For example, after turning into a cool tone, the image of the lookup texture will look like this:

![](../../documents/asset/gl/img/crispwinter.png)

Then the texture image is used as the value of the configuration item, and you can get the same effect in Photoshop.

Of course, if you just want to get a screenshot, you don't have to do it anymore, but if you want to easily adjust to the ideal color in real-time interactive works, this is very useful. Native path: lookupTexture. Native declaration: string|HTMLImageElement|HTMLCanvasElement. Applicable native nodes: componentPostEffectMixinOption.postEffect.colorCorrection. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
