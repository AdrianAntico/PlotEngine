"""Active atlas programs use the current public API and keep supplied values."""
from pathlib import Path
import polars as pl
import plotengine as pe

ROOT = Path(__file__).resolve().parents[2]
ATLAS = ROOT / "inst" / "examples" / "visual-excellence-2"
BANNED = ("y_label", "ylim", "palette=", "cell_border", "vi_customize", ".customize(", "vi.layer(", "open_chart")


def test_visual_excellence_sources_use_the_current_api():
    for name in ("atlas.py", "atlas.R", "README.md"):
        text = (ATLAS / name).read_text(encoding="utf-8")
        for token in BANNED:
            assert token not in text, (name, token)


def test_share_frame_and_heatmap_domain_survive_save_open(tmp_path):
    steps = pl.DataFrame({"step": [0, 1], "share_a": [40, 40], "share_b": [35, 35], "share_c": [25, 25]})
    share = pe.Areas(
        data=steps, x="step", y=["share_a", "share_b", "share_c"], stacked=True,
        YAxisParams=pe.YAxisParams(name="Supplied share", min=0, max=100),
        LegendParams=pe.LegendParams(show=True),
    )
    axis = share.option["yAxis"]
    axis = axis[0] if isinstance(axis, list) else axis
    assert axis["min"] == 0 and axis["max"] == 100
    assert [series.get("stack") for series in share.option["series"]] == ["supplied", "supplied", "supplied"]
    heat = pe.Heatmap(
        data=pl.DataFrame({"period": ["Jan"], "feature": ["Signal"], "intensity": [None]}),
        x="period", y="feature", value="intensity", domain=(-1, 1),
        LabelParams=pe.LabelParams(show=True),
        LegendParams=pe.LegendParams(show=False),
    )
    scale = heat.option["visualMap"]
    scale = scale[0] if isinstance(scale, list) else scale
    assert scale["min"] == -1 and scale["max"] == 1
    assert heat.option["legend"]["show"] is False
    archive = tmp_path / "share.vi"
    pe.Save(share, archive)
    opened = pe.Open(archive)
    assert opened.option == share.option
    assert opened.data().equals(share.data())
