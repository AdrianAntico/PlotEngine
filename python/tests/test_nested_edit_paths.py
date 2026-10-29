import polars as pl
import pytest
import visualization_intelligence as vi

def example():
 d=pl.DataFrame(dict(t=[0,0,1,1],id=['A','B']*2,x=[-0.,1.0000000000000002]*2,y=[1.,2.,3.,4.]))
 w=vi.World(d,vi.Points(d.head(2),'x','y',title='Phase'),vi.Bars(d.head(2),'id','y',title='Magnitude'),time='t',keys='id')
 return vi.Tabs(vi.Lines(d.head(2),'x','y'),w,titles=['Context','Dynamics'])

def test_nested_paths_preserve_unaffected_views_frames_and_portable_spec(tmp_path):
 world=example();original=world.to_spec();edited=world.edit_view(('Dynamics','Phase'),title='Revised phase')
 assert edited.charts[0] is world.charts[0]
 assert edited.charts[1].charts[1] is world.charts[1].charts[1]
 assert edited.charts[1].charts[0]._frames['frames'] is world.charts[1].charts[0]._frames['frames']
 assert edited.charts[1].charts[0].option['title']['text']=='Revised phase'
 assert world.to_spec()==original
 reopened=vi.open_chart(edited.save(tmp_path/'world.vi'));assert reopened.to_spec()==edited.to_spec()
 numeric=world.edit_view([1,0],title='Revised phase');assert numeric.to_spec()==edited.to_spec()
 changed=world.charts[1].charts[0].data().with_columns((pl.col('y')+1).alias('y'))
 revised=world.edit_view(('Dynamics','Phase'),data=changed)
 assert revised.charts[1].charts[1] is world.charts[1].charts[1]
 assert revised.charts[1].charts[0].data()['y'].to_list()==[2.,3.,4.,5.]
 assert world.charts[1].charts[0].data()['y'].to_list()==[1.,2.,3.,4.]

@pytest.mark.parametrize('path',[(),[],(True,),('Missing',),(1,7),(0,0),(1,'Missing'),(1,1.5)])
def test_invalid_paths_refuse_without_mutation(path):
 w=example();before=w.to_spec()
 with pytest.raises(vi.VIError,match='VI_VIEW'):w.edit_view(path,title='x')
 assert w.to_spec()==before
