from pathlib import Path
import polars as pl
import visualization_intelligence as vi


def states():
    return pl.DataFrame({
        "t": [1, 1, 2, 2, 2],
        "id": ["A", "B", "A", "B", "C"],
        "x": [0, 1, 0, 1, 2],
        "y": [1.0, 2.0, 5.0, 2.0, 3.0],
        "hold": [200, 200, 80, 80, 80],
        "scenario": ["base", "base", "base", "base", "base"],
    })


def test_repeated_entity_is_refused_in_every_state():
    extra = states().filter((pl.col("t") == 1) & (pl.col("id") == "A"))
    dup = pl.concat([states(), extra], how="vertical")
    for kwargs in ({}, {"emphasize": "change"}):
        try:
            vi.Evolution(dup, "x", "y", time="t", keys="id", **kwargs)
        except vi.VIError as error:
            assert "at most one row" in str(error)
        else:
            raise AssertionError("a repeated entity inside a state should be refused")


def test_scatter_frames_show_the_supplied_identity():
    named = vi.Evolution(states(), "x", "y", time="t", keys="id", type="scatter")
    assert named.option["series"][0]["encode"]["label"] == "id"
    assert named.option["series"][0]["label"]["show"] is True
    quiet = vi.Evolution(states(), "x", "y", time="t", keys="id", type="scatter", labels=False)
    assert quiet.option["series"][0].get("encode", {}).get("label") != "id"


def test_holding_is_per_state_and_emphasis_is_display_only():
    player = vi.Evolution(states(), "x", "y", time="t", keys="id", scenario="scenario", holding="hold", emphasize="change")
    assert player._frames["holdings"] == [200.0, 80.0]
    first = player._frames["frames"][0]["metadata"]["display_change"]
    second = player._frames["frames"][1]["metadata"]["display_change"]
    assert first["previous"] is None and first["changed"] == []
    assert second["previous"] == 1
    assert second["changed"] == ["A"]
    assert "C" in second["appeared"]
    assert "B" not in second["changed"] and "B" not in second["appeared"]
    marked = player._frames["frames"][1]["widget"]["option"]["series"]
    ring = next(series for series in marked if series.get("id") == "vi:change")
    assert [0, 5.0] in ring["data"]
    assert [1, 2.0] not in ring["data"]
    assert player._frames["frames"][1]["widget"]["option"]["dataset"][0]["source"]["y"][0] == 5.0


def test_holding_disagreement_and_short_dwell_are_refused():
    broken = states().with_columns(pl.Series("hold", [200, 180, 80, 80, 80]))
    try:
        vi.Evolution(broken, "x", "y", time="t", keys="id", holding="hold")
    except vi.VIError as error:
        assert "holding" in str(error).lower()
    else:
        raise AssertionError("disagreeing holdings should be refused")
    short = states().with_columns(pl.lit(10).alias("hold"))
    try:
        vi.Evolution(short, "x", "y", time="t", keys="id", holding="hold")
    except vi.VIError as error:
        assert "16" in str(error)
    else:
        raise AssertionError("a holding below 16 ms should be refused")


def test_reopen_keeps_holding_and_a_timing_edit_keeps_the_dwell(tmp_path: Path):
    player = vi.Evolution(states(), "x", "y", time="t", keys="id", holding="hold", emphasize="change", interval=500)
    opened = vi.open_chart(player.save(tmp_path / "player.vi"))
    assert opened._frames["holdings"] == [200.0, 80.0]
    assert opened._frames["frames"][1]["metadata"]["display_change"]["changed"] == ["A"]
    edited = opened.evolve(interval=250)
    assert edited._frames["holdings"] == [200.0, 80.0]
    assert edited._frames["interval"] == 250
    plain = vi.Evolution(states(), "x", "y", time="t", keys="id")
    assert "holdings" not in plain._frames
