import polars as pl
import pytest
import plotengine as pe

def test_vector_aspect_is_explicit_retained_and_persistent(tmp_path):
    d=pl.DataFrame(dict(x=[-0.0,0.0],y=[0.0,0.0],xe=[4.0,0.0],ye=[0.0,1.0000000000000002]))
    g=pe.Vectors(d,x="x",y="y",xend="xe",yend="ye")
    before=pe.PlotOption(g)
    assert before["viEqualUnit"] is True
    auto=pe.Update(g,aspect="auto")
    assert pe.PlotOption(auto)["viEqualUnit"] is False
    equal=pe.Update(auto,aspect="equal")
    assert pe.PlotOption(equal)["viEqualUnit"] is True
    assert pe.PlotOption(equal)["series"]==before["series"]
    file=tmp_path/"vectors.json";pe.Save(equal,file)
    assert pe.PlotOption(pe.Open(file))["viEqualUnit"] is True
    with pytest.raises(ValueError,match="equal or auto"):pe.Update(g,aspect="stretch")
    with pytest.raises(ValueError,match="Vectors only"):pe.Update(pe.Points(pl.DataFrame(dict(x=[0.0],y=[1.0])),x="x",y="y"),aspect="equal")

    with pytest.raises(ValueError,match="linear value axes"):pe.Update(g,AxisParams=pe.AxisParams(XAxisParams=pe.XAxisParams(type="log")))
    independent=pe.Update(g,aspect="auto",AxisParams=pe.AxisParams(XAxisParams=pe.XAxisParams(type="log")))
    axis=pe.PlotOption(independent)["xAxis"]
    assert (axis[0] if isinstance(axis,list) else axis)["type"]=="log"

    configured=pe.Update(g,aspect="auto",GridParams=pe.GridParams(left=64,width="60%",height="30%"))
    assert all(branch.get("option",{}).get("grid",{}).get("width")=="60%" for branch in pe.PlotOption(configured).get("media",[]))
