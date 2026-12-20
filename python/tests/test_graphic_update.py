import plotengine as pe


def test_native_graphic_update_preserves_all_annotations():
    """Exercise multi-chunk validation with heterogeneous native style properties."""
    plot = pe.NativeChart(
        XAxisParams=pe.XAxisParams(type="value"),
        YAxisParams=pe.YAxisParams(type="value"),
        SeriesParams=pe.SeriesParams(type="line", data=[[0, 1], [1, 2]]),
    )
    labels = [
        pe.GraphicParams(
            type="text",
            x=20 + i % 4 * 100,
            y=20 + i // 4 * 22,
            z=100,
            silent=True,
            StyleParams=pe.StyleParams(
                text=f"Flight {i}",
                font="bold 16px Arial",
                fill="#54f4cf",
                align="left",
                verticalAlign="top",
            ),
        )
        for i in range(32)
    ]
    updated = pe.Update(plot, width=1040, GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(*labels)))
    assert [g["style"]["text"] for g in updated.option["graphic"]] == [
        f"Flight {i}" for i in range(32)
    ]
