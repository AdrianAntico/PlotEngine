import polars as pl
import pytest
import plotengine as pe

def test_retained_sizing_preserves_data_objects_and_nested_archive(tmp_path):
 d=pl.DataFrame({'x':['A','B'],'y':[1.0000000000000002,-0.]})
 c=pe.Lines(d,x='x',y='y');before=pe.PlotOption(c)
 changed=pe.Update(c,width='80%',height=320)
 assert changed.width=='80%' and changed.height==320
 assert c.width=='100%' and c.height==460
 assert changed._datasets is c._datasets and changed._option is c._option
 assert pe.PlotOption(changed)==before
 b=pe.Display({'first':c,'second':c})
 edited=pe.Update(b,view='first',width=480,height=360)
 assert edited.charts[1] is c
 path=tmp_path/'sized.json';pe.Save(edited,path);opened=pe.Open(path)
 assert (opened.charts[0].width,opened.charts[0].height)==(480,360)
 assert (opened.charts[1].width,opened.charts[1].height)==('100%',460)
 reset=pe.Update(changed,width=None,height=None)
 assert (reset.width,reset.height)==('100%',460)
 for value in (-1,float('inf'),'10px;display:none'):
  with pytest.raises(ValueError):pe.Update(c,height=value)
