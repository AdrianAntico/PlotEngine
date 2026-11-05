import plotengine as pe
import polars as pl
import pytest

@pytest.mark.parametrize("theme",["nocturne","editorial"])
def test_targeted_ink_survives_generated_phone_branch_and_archive(theme,tmp_path):
    data=pl.DataFrame({"x":["A","B","C"],"value":[-0.,1.0000000000000002,2.5],"comparison":[1.,2.,3.]})
    chart=pe.Lines(data,x="x",y=["value","comparison"])
    chart=pe.Update(chart,series=pe.series(target="comparison",lineStyle=pe.lineStyle(width=5)))
    pe.Save(chart,tmp_path/"before-theme.json")
    assert pe.PlotOption(pe.Open(tmp_path/"before-theme.json"))==pe.PlotOption(chart)
    chart=pe.Update(chart,theme=theme)
    pe.Save(chart,tmp_path/"chart.json")
    restored=pe.Open(tmp_path/"chart.json")
    assert pe.PlotOption(restored)==pe.PlotOption(chart)
    option=pe.PlotOption(restored)
    assert option["series"][1]["lineStyle"]["width"]==5
    phone=next(b for b in option["media"] if b.get("query",{}).get("maxWidth")==420)
    assert phone["option"]["series"][1]["lineStyle"]["width"]==5
    assert phone["option"]["series"][0]["lineStyle"]["width"]==option["series"][0]["lineStyle"]["width"]
    assert "data" not in phone["option"]["series"][1]
    assert restored.data().equals(data)

def test_authored_native_media_remains_authoritative():
    data=pl.DataFrame({"x":["A","B"],"value":[1.,2.],"comparison":[2.,3.]})
    chart=pe.Lines(data,x="x",y=["value","comparison"])
    chart=pe.Update(chart,series=pe.series(target="comparison",lineStyle=pe.lineStyle(width=5)),media=[pe.media(query=pe.query(maxWidth=420),option=pe.option(series=[pe.series(type='line', id="vi:0:1:comparison",lineStyle=pe.lineStyle(width=9))]))])
    assert pe.PlotOption(chart)["media"][0]["option"]["series"][0]["lineStyle"]["width"]==9
