"""Publication work limits and correctness, including mutable inputs."""
import json
import polars as pl
import pytest
import plotengine as pe
from plotengine import basis
from plotengine._data import VIError
from plotengine.design import _chart_defaults
from plotengine._panels import ReaderPanel


def test_validation_cache_uses_complete_current_rows():
    basis._checked_small.cache_clear()
    opt = {"title": {"text": "One"}}
    basis.refuse(opt)
    basis.refuse(opt)
    assert basis._checked_small.cache_info().hits == 1
    opt["title"]["text"] = ["One", "Two"]
    with pytest.raises(VIError, match="CONFIG_INVALID"):
        basis.refuse(opt)
    opt["title"]["text"] = "One"
    basis.refuse(opt)
    assert basis._checked_small.cache_info().hits == 2


def test_default_composition_reuses_validated_registry():
    frame = pl.DataFrame({"x":["a","b"], "y":[1,2]})
    chart = pe.Bars(frame,"x","y")
    board = pe.Display([chart,chart],kind="board")
    assert board._designs is _chart_defaults()
    first = board._designs.inspect()
    first.clear()
    assert board._designs.inspect()
    assert pe.Mount(board)["charts"][0]["value"]["option"]["dataset"]


def test_separate_readers_keep_sandbox_and_content(monkeypatch):
    class Owner:
        @staticmethod
        def Open(path):
            return {"contract":"tableengine.table"}
        @staticmethod
        def Render(value):
            return '<p title="&amp;">A &amp; B</p>'
    monkeypatch.setattr("plotengine._panels._engine",lambda name: Owner)
    reader = ReaderPanel("TableEngine","{}")
    chart=pe.Display([reader],kind="board")
    default=pe.Mount(chart)
    raw=pe.Mount(chart,separate_readers=True)
    from html import escape
    assert raw["documents"]==[Owner.Render(None)]
    assert 'sandbox="allow-scripts allow-downloads allow-modals"' in raw["markup"]
    assert raw["markup"].replace('data-document="0"', 'srcdoc="'+escape(raw["documents"][0])+'"')==default["markup"]
    assert json.loads(raw["json"])["markup"]==raw["markup"]
    with pytest.raises(TypeError):
        pe.Mount(chart,separate_readers=1)
