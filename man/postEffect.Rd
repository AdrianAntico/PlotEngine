\name{postEffect}
\alias{postEffect}
\title{postEffect native ECharts configuration}
\description{Typed configuration for PlotEngineField\_postEffect. Omission inherits existing values; explicit NULL clears a value.}
\usage{postEffect(`colorCorrection` = .pe_missing, `enable` = .pe_missing, `FXAA` = .pe_missing, `SSAO` = .pe_missing, `bloom` = .pe_missing, `depthOfField` = .pe_missing, `edge` = .pe_missing, `screenSpaceAmbientOcclusion` = .pe_missing, `screenSpaceReflection` = .pe_missing)}
\arguments{
\item{colorCorrection}{Controls the native color correction setting of PlotEngineField_postEffect. Native path: colorCorrection. Native declaration: Object. Applicable native nodes: LinesGLSeriesOption.postEffect, ScatterGLSeriesOption.postEffect, componentPostEffectMixinOption.postEffect. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{enable}{Controls the native enable setting of PlotEngineField_postEffect. Native path: enable. Native declaration: boolean. Applicable native nodes: LinesGLSeriesOption.postEffect, ScatterGLSeriesOption.postEffect, componentPostEffectMixinOption.postEffect. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{FXAA}{After opening [postEffect](option-gl.series-map3D.md#postEffect), WebGL's default MSAA (Multi Sampling Anti Aliasing) will not work. At this time, FXAA (Fast Approximate Anti-Aliasing) can solve the anti-aliasing problem quickly and easily. FXAA blurs the edge of the scene to solve the problem of aliasing. It works well on some scenes, but in echarts-gl, you need to ensure that the edges of many texts and lines are sharp and clear, so FXAA is not suitable. At this point we can use supersampling by setting a higher `devicePixelRatio` as follows:

```
var chart = echarts.init(dom, null, \{
    devicePixelRatio: 2
\})
```

However, setting a higher `devicePixelRatio` has high requirements for computer performance, so more often we recommend using [temporalSuperSampling](option-gl.series-map3D.md#temporalSuperSampling) in echarts-gl. After the picture is still, it will continue to sample multiple times and taken at several instances inside the pixel and an average color value is calculated.,thus achieving anti-aliasing effect. Native path: FXAA. Native declaration: Object. Applicable native nodes: componentPostEffectMixinOption.postEffect. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{SSAO}{Same as [screenSpaceAmbientOcclusion](option-gl.series-map3D.md#postEffect.screenSpaceAmbientOcclusion) Native path: SSAO. Native declaration: Object. Applicable native nodes: componentPostEffectMixinOption.postEffect. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{bloom}{Bloom is used to reproducing the effects that occur in real cameras when taking pictures in a bright environment. Because traditional RGB can only represent colors in the range of '0 - 255', so we need to use the bloom effect simulates fringes of light extending from the borders of bright areas, creating the illusion of a bright light overwhelming the camera. As shown below：

![](../../documents/asset/gl/img/globe-posteffect-bloom.png) Native path: bloom. Native declaration: Object. Applicable native nodes: componentPostEffectMixinOption.postEffect. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{depthOfField}{Depth of Field is a post-processing effect that simulates the focus properties of a camera. The area of focus is clear, and the area away from the focus is gradually blurred.

The depth of field effect allows the observer to focus on the area of focus and make the picture feel stronger. Large depth of field can also create a macro model effect.

The following are the differences between turning off and turning on the depth of field effect.

![](../../documents/asset/gl/img/geo-no-dof.png "Disable") ![](../../documents/asset/gl/img/geo-dof.png "Enable") Native path: depthOfField. Native declaration: Object. Applicable native nodes: componentPostEffectMixinOption.postEffect. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{edge}{Controls the native edge setting of PlotEngineField_postEffect. Native path: edge. Native declaration: Typed nested option, target selector, or native open value as declared.. Applicable native nodes: componentPostEffectMixinOption.postEffect. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{screenSpaceAmbientOcclusion}{The ambient occlusion post-processing effect darkens the corners, holes, crevices, and areas where most light can\eqn{\backslash}`t reach. It is a supplement to the traditional shadow map, which makes the whole scene more natural and layered.

Below is a comparison of the effects of no SSAO and SSAO:

![](../../documents/asset/gl/img/geo-no-ssao.png "No SSAO") ![](../../documents/asset/gl/img/geo-ssao.png "SSAO") Native path: screenSpaceAmbientOcclusion. Native declaration: Object. Applicable native nodes: componentPostEffectMixinOption.postEffect. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{screenSpaceReflection}{Controls the native screen space reflection setting of PlotEngineField_postEffect. Native path: screenSpaceReflection. Native declaration: Typed nested option, target selector, or native open value as declared.. Applicable native nodes: componentPostEffectMixinOption.postEffect. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
