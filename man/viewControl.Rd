\name{viewControl}
\alias{viewControl}
\title{viewControl native ECharts configuration}
\description{Typed configuration for PlotEngineField\_viewControl. Omission inherits existing values; explicit NULL clears a value.}
\usage{viewControl(`alpha` = .pe_missing, `animation` = .pe_missing, `animationDurationUpdate` = .pe_missing, `animationEasingUpdate` = .pe_missing, `autoRotate` = .pe_missing, `autoRotateAfterStill` = .pe_missing, `autoRotateDirection` = .pe_missing, `autoRotateSpeed` = .pe_missing, `beta` = .pe_missing, `center` = .pe_missing, `damping` = .pe_missing, `distance` = .pe_missing, `maxAlpha` = .pe_missing, `maxBeta` = .pe_missing, `maxDistance` = .pe_missing, `maxOrthographicSize` = .pe_missing, `minAlpha` = .pe_missing, `minBeta` = .pe_missing, `minDistance` = .pe_missing, `minOrthographicSize` = .pe_missing, `orthographicSize` = .pe_missing, `panMouseButton` = .pe_missing, `panSensitivity` = .pe_missing, `projection` = .pe_missing, `rotateMouseButton` = .pe_missing, `rotateSensitivity` = .pe_missing, `targetCoord` = .pe_missing, `zoomSensitivity` = .pe_missing)}
\arguments{
\item{alpha}{The angle of view is around the x-axis, which is the angle of rotation up and down. With [beta](option-gl.globe.md#light.main.beta) you can control the direction of the perspective.

As shown below：

![](../../documents/asset/gl/img/view-alpha-beta.png) Native path: alpha. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animation}{Whether to enable animation. Native path: animation. Native declaration: boolean. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDurationUpdate}{The duration time for update the transition animation. Native path: animationDurationUpdate. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasingUpdate}{The easing effect for update transition animation. Native path: animationEasingUpdate. Native declaration: string. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{autoRotate}{Whether to enable the angle of view to automatically rotate around the object. Native path: autoRotate. Native declaration: boolean. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{autoRotateAfterStill}{The time interval for automatic rotation to resume after the mouse is still. Valid after opening [autoRotate](option-gl.globe.md#viewControl.autoRotate). Native path: autoRotateAfterStill. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{autoRotateDirection}{The direction in which the object auto rotates. The default is `'cw'` means clockwise from top to bottom, and can also use `'ccw'` means counterclockwise from top to bottom. Native path: autoRotateDirection. Native declaration: string. Literal alternatives: \{"string": ["cw", "ccw"]\}. Other declared type alternatives remain available. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{autoRotateSpeed}{The speed at which the object auto rotates. The unit is `angle/second`, the default is `10`, which is a turn of `36` seconds. Native path: autoRotateSpeed. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{beta}{The angle of view is around the y-axis, which is the angle of rotation from left to right. Native path: beta. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{center}{At the center of the angle of view, the rotation will also rotate around this center point. The default is `[0,0,0]`. Native path: center. Native declaration: Array. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{damping}{The damping when the mouse is rotated, zoomed, etc. When it is greater than 0, the angle of view will continue to move (rotate and zoom) due to certain inertia after the mouse is still. Native path: damping. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{distance}{The distance of the default perspective from the subject. For [globe](option-gl.globe.md), the distance from the Earth's surface is the distance from the center origin for other components such as [grid3D](option-gl.grid3D.md) and [geo3D](option-gl.geo3D.md). Valid when [projection](option-gl.globe.md#viewControl.projection) is `'perspective'`. Native path: distance. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{maxAlpha}{The maximum alpha value to rotate up and down. That is, the angle of view can be rotated to the lowest angle. Native path: maxAlpha. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{maxBeta}{The maximum beta value to rotate left and right rotation. That is, the angle of view can be rotated to the rightmost angle. Native path: maxBeta. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{maxDistance}{The angle of view can be extended to the maximum distance of the subject by mouse control. Valid when [projection](option-gl.globe.md#viewControl.projection) is `'perspective'`. Native path: maxDistance. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{maxOrthographicSize}{The maximum value of the orthogonal projection scaling. Valid when [projection](option-gl.globe.md#viewControl.projection) is `'orthographic'`. Native path: maxOrthographicSize. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{minAlpha}{The minimum alpha value to rotate up and down. That is, the angle of view can be rotated to reach the uppermost angle. Native path: minAlpha. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{minBeta}{The minimum beta value to rotate left and right. That is, the angle of view can be rotated to the leftmost angle. Native path: minBeta. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{minDistance}{The angle of view is controlled by the mouse to bring the minimum distance to the subject. Valid when [projection](option-gl.globe.md#viewControl.projection) is `'perspective'`. Native path: minDistance. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{minOrthographicSize}{The minimum value of the orthogonal projection scaling. Valid when [projection](option-gl.globe.md#viewControl.projection) is `'orthographic'` Native path: minOrthographicSize. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{orthographicSize}{The size of the orthogonal projection. Valid when [projection](option-gl.globe.md#viewControl.projection) is `'orthographic'`. Native path: orthographicSize. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{panMouseButton}{The mouse button used for panning operation supports:

*   `'left'` left mouse button (default)

*   `'middle'` middle mouse button

*   `'right'` right mouse button


Note: If set to the right mouse button, the default context menu will be blocked. Native path: panMouseButton. Native declaration: string. Literal alternatives: \{"string": ["left", "middle", "right"]\}. Other declared type alternatives remain available. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{panSensitivity}{The sensitivity of the panning operation, the greater the value, the more sensitive. Supports the use of arrays to set the horizontal and vertical translation sensitivity.

The default is `1`.

Cannot pan after setting to `0`. Native path: panSensitivity. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{projection}{The way of projection, the default is `'perspective'` projection, also supports setting to `'orthogonal'` projection. Native path: projection. Native declaration: string. Literal alternatives: \{"string": ["perspective", "orthographic", "isometric"]\}. Other declared type alternatives remain available. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{rotateMouseButton}{The mouse button used for the rotation operation supports:

*   `'left'` left mouse button

*   `'middle'` middle mouse button (default)

*   `'right'` right mouse button


Note: If set to the right mouse button, the default context menu will be blocked. Native path: rotateMouseButton. Native declaration: string. Literal alternatives: \{"string": ["left", "middle", "right"]\}. Other declared type alternatives remain available. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{rotateSensitivity}{The sensitivity of the rotation operation. The greater the value, the more sensitive. Supports the use of arrays to set the horizontal and vertical rotation sensitivity separately.

The default is `1`.

Cannot be rotated after setting to `0`.

```
// can't rotate
rotateSensitivity: 0
// can only be rotated horizontally
rotateSensitivity: [1, 0]
//  can only rotate vertically
rotateSensitivity: [0, 1]
``` Native path: rotateSensitivity. Native declaration: number|Array. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{targetCoord}{Position the longitudes and latitudes. Ignore [alpha](option-gl.globe.md#viewControl.alpha) and [beta](option-gl.globe.md#viewControl.beta) after the setting.

```
viewControl: \{
    // locate in BeiJing
    targetCoord: [116.46, 39.92]
\}
``` Native path: targetCoord. Native declaration: Array. Applicable native nodes: GlobeOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zoomSensitivity}{The sensitivity of the zoom operation, the larger the value, the more sensitive. The default is `1`.

Can`t be scaled after setting to`0\eqn{\backslash}`. Native path: zoomSensitivity. Native declaration: number. Applicable native nodes: GlobeOption.viewControl, Grid3DOption.viewControl, componentViewControlMixinOption.viewControl. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
