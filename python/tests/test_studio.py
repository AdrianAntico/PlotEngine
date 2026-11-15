import base64
import struct

import plotengine as pe
import polars as pl
import pytest

from plotengine.studio import StudioSession


def create(session, family="Lines", data=None, mapping=None, **kwargs):
    args = dict(type="create", newArtifactId="analysis", hostRevision="h1", family=family,
                mapping=mapping or {"x": "x", "y": "y"})
    if data is not None:
        args["data"] = data
    return session.execute(args | kwargs)


def target(result, type_, **kwargs):
    return dict(type=type_, artifactId=result["artifactId"], expectedRevision=result["revision"], **kwargs)


def test_native_source_values_and_archive(tmp_path):
    session = StudioSession()
    data = {"x": ["a", "b"], "y": [-0.0, 1.0000000000000002]}
    initial = create(session, data=data)
    assert initial["ok"], initial
    program = initial["source"]
    result = {}
    exec(program, result)
    original = result["chart"]
    styled = session.execute(target(initial, "edit", appearance={"theme": "studio", "TitleParams": {"text": "Retained"},
        "MarkLineParams": {"DataParams": {"name": "Goal", "yAxis": 0.5}}}))
    assert styled["ok"], styled
    document = session.execute(target(styled, "snapshot"))
    path = tmp_path / "chart.plotengine"
    path.write_bytes(base64.b64decode(document["archive"]))
    chart = pe.Open(path)
    assert chart.option["title"]["text"] == "Retained"
    assert chart.option["series"][0]["markLine"]["data"] == [{"name": "Goal", "yAxis": 0.5}]
    verified_source = {}
    exec(styled["source"], verified_source)
    assert verified_source["chart"].option["series"][0]["markLine"] == chart.option["series"][0]["markLine"]
    pack = lambda table: [struct.pack(">d", value) for value in table["y"]]
    assert pack(chart.data()) == pack(original.data())
    rebuilt = session.execute(target(styled, "edit", source=styled["source"].replace("Retained", "Rebuilt")))
    assert rebuilt["ok"] and rebuilt["summary"]["title"] == "Rebuilt"
    undone = session.execute(target(rebuilt, "undo"))
    assert undone["summary"]["title"] == "Retained"
    redone = session.execute(target(undone, "redo"))
    assert redone["summary"]["title"] == "Rebuilt"
    opened = session.execute(target(redone, "open", archive=document["archive"], newArtifactId="file", hostRevision="f1"))
    assert opened["ok"] and opened["summary"]["title"] == "Retained"
    assert session.execute(target(opened, "export", format="html"))["files"][0]["name"] == "chart.html"
    pytest.importorskip("pptx")
    from io import BytesIO
    from pptx import Presentation
    refused = session.execute(target(opened, "export", format="pptx"))
    assert not refused["ok"] and "markLine" in refused["message"]
    plain = StudioSession()
    publication = create(plain, data=data)
    exported = plain.execute(target(publication, "export", format="pptx"))
    assert exported["ok"], exported
    files = {file["name"]: base64.b64decode(file["bytes"]) for file in exported["files"]}
    deck = Presentation(BytesIO(files["chart.pptx"]))
    assert any(shape.has_chart for shape in deck.slides[0].shapes)
    assert "chart.slides.json" in files



@pytest.mark.parametrize("family,data,mapping,settings", [
    ("Areas", {"x": ["a", "b"], "y": [1, 2]}, {"x": "x", "y": "y"}, {"smooth": True}),
    ("Bars", {"x": ["a", "b"], "y": [1, 2]}, {"x": "x", "y": "y"}, {}),
    ("Points", {"x": [1, 2], "y": [4, 7]}, {"x": "x", "y": "y"}, {}),
    ("Heatmap", {"x": ["a", "b"], "y": ["m", "m"], "z": [1, 2]},
     {"x": "x", "y": "y", "value": "z"}, {"domain": [0, 3]}),
    ("Candles", {"x": ["a", "b"], "o": [3, 4], "c": [4, 5], "l": [1, 3], "h": [5, 6]},
     {"x": "x", "open": "o", "close": "c", "low": "l", "high": "h"}, {}),
    ("Forest", {"name": ["a", "b"], "estimate": [3, 4], "low": [2, 3], "high": [4, 5]},
     {"label": "name", "estimate": "estimate", "lower": "low", "upper": "high"}, {"reference": 0}),
])
def test_family_mount(family, data, mapping, settings):
    session = StudioSession()
    result = create(session, family, data, mapping, settings=settings)
    assert result["ok"], result
    mounted = session.execute(target(result, "render"))
    assert mounted["ok"] and '"plotengine.mount"' in mounted["mount"]


def test_host_permission_concurrency_and_acknowledgment():
    table = pl.DataFrame({"x": ["a", "b"], "y": [5, 9]})
    session = StudioSession(datasets=lambda ref: table, allow=lambda kind, *args: kind != "export")
    first = create(session, datasetRef="dataset-v1")
    assert first["ok"] and first["datasetRef"] == "dataset-v1"
    assert session.execute(target(first, "export", format="html"))["code"] == "forbidden"
    saved = session.execute(target(first, "save", hostRevision="h1"))
    assert saved["ok"] and saved["savedRevision"] is None
    edit = session.execute(target(first, "edit", appearance={"TitleParams": {"text": "New edit"}}))
    assert edit["ok"]
    assert session.execute(target(first, "undo"))["code"] == "stale_revision"
    assert session.execute({"type": "ackSave", "artifactId": "other", "ticket": saved["ticket"]})["code"] == "invalid_ack"
    reply = session.execute({"type": "ackSave", "artifactId": "analysis", "ticket": saved["ticket"], "accepted": True, "hostRevision": "h2"})
    assert reply["ok"] and reply["savedRevision"] == first["revision"] and reply["revision"] == edit["revision"]
    assert session.execute(target(edit, "save", hostRevision="h1"))["code"] == "stale_host_revision"
    assert session.execute(target(edit, "edit", source="import os\nos.system('do not execute')"))["code"] == "unsupported_source"
    assert session.execute({"type": "destroy"})["ok"]
    assert session.execute({"type": "state"})["code"] == "disposed"
