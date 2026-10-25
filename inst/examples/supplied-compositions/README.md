# Supplied three-component compositions

This workflow displays supplied fractional barycentric coordinates for three named components. Pure-component vertices and mixed rows are literal fixtures. A scenario selector changes the supplied records; an identity selector exposes the exact three component values. VI performs only the declared display projection, not estimation, closure checking, normalization, probabilities or mixture fitting.

The caller supplies already prepared fractions with a+b+c=1. The display uses x=b+c/2 and y=sqrt(3)*c/2. Values are not silently normalized or clamped; original a/b/c remain the tooltip values and retained metadata. Outside-simplex supplied coordinates are not classified as analytically invalid. Missing/nonfinite coordinates cannot be located and are refused as a representation limitation.

Execution receipt pending. No general 3D, compositional inference or uncertainty-region claim.
