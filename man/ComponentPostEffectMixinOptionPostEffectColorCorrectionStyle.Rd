\name{ComponentPostEffectMixinOptionPostEffectColorCorrectionStyle}
\alias{ComponentPostEffectMixinOptionPostEffectColorCorrectionStyle}
\title{ComponentPostEffectMixinOptionPostEffectColorCorrectionStyle native ECharts configuration}
\description{Typed configuration for componentPostEffectMixinOption.postEffect.colorCorrection. Omission inherits existing values; explicit NULL clears a value.}
\usage{ComponentPostEffectMixinOptionPostEffectColorCorrectionStyle(`brightness` = .pe_missing, `contrast` = .pe_missing, `enable` = .pe_missing, `exposure` = .pe_missing, `lookupTexture` = .pe_missing, `saturation` = .pe_missing)}
\arguments{
\item{brightness}{The brightness of the image. Native path: brightness. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{contrast}{The contrast of the image. Native path: contrast. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{enable}{Whether to enable the color correction. Native path: enable. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{exposure}{The exposure of the image. Native path: exposure. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lookupTexture}{Color correction lookup texture, recommended.

The color correction lookup texture is a texture image like the one below.

![](../../documents/asset/gl/img/lookup.png)

This is the basic lookup texture image that you can use directly. To adjust the color of the scene to the effect you want, you can take a screenshot of the scene and adjust the color to the desired effect in image processing software such as Photoshop. Then apply the same adjustment to the image of the lookup texture above.

For example, after turning into a cool tone, the image of the lookup texture will look like this:

![](../../documents/asset/gl/img/crispwinter.png)

Then the texture image is used as the value of the configuration item, and you can get the same effect in Photoshop.

Of course, if you just want to get a screenshot, you don't have to do it anymore, but if you want to easily adjust to the ideal color in real-time interactive works, this is very useful. Native path: lookupTexture. Native declaration: string|HTMLImageElement|HTMLCanvasElement. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{saturation}{The saturation of the image. Native path: saturation. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
