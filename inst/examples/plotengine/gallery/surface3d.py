import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'x': [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0],
    'y': [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0],
    'z': [-0.0, 1.0000000000000002, 2.0, 1.0, 1.0, 3.0, 4.0, 2.0, 2.0, 4.0, 6.0, 3.0, 1.0, 2.0, 3.0, 2.0]
})
print(data)

chart = pe.Surface3D(
    data,
    x='x',
    y='y',
    z='z',
    SeriesParams=pe.SeriesParams(shading='realistic'),
    theme='nocturne',
    TitleParams=pe.TitleParams(
        text='Explore a supplied surface',
        subtext='Sixteen supplied grid values; no fitted model or estimator',
    ),
    Grid3DParams=pe.Grid3DParams(
        ViewControlParams=pe.ViewControlParams(
            alpha=30,
            beta=35,
            distance=180,
            autoRotate=False,
        ),
    ),
    RealisticMaterialParams=pe.RealisticMaterialParams(
        roughness=0.45,
        metalness=0.15,
    ),
)
chart
