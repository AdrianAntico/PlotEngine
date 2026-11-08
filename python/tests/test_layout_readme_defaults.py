import polars as pl
import plotengine as pe

def test_ordinary_connections_and_group_names_are_deliberate():
    d=pl.DataFrame({'x':['a','b','a','b'],'g':['North','North','South','South'],'y':[1.,2.,3.,4.]})
    c=pe.Lines(d,x='x',y='y',group='g')
    assert [s['name'] for s in c.option['series']]==['North','South']
    assert all(s.get('smooth',False) is False for s in c.option['series'])
    authored=pe.Lines(d,x='x',y='y',group='g',smooth=True)
    assert all(s['smooth'] is True for s in authored.option['series'])
    assert c.data().equals(d)

def test_authored_axis_and_media_layout_remain_owned():
    d=pl.DataFrame({'x':['a','b'],'y':[-0.,1.0000000000000002]})
    c=pe.Lines(d,x='x',y='y',AxisParams=pe.AxisParams(YAxisParams=pe.YAxisParams(nameGap=91)))
    a=c.option['yAxis'];a=a[0] if isinstance(a,list) else a
    assert a['nameGap']==91 and a['viLayoutOwned'] is True
    c=pe.Update(c,AxisParams=pe.AxisParams(YAxisParams=pe.YAxisParams(nameGap=31)))
    a=c.option['yAxis'];a=a[0] if isinstance(a,list) else a
    assert a['nameGap']==31 and a['viLayoutOwned'] is True
    assert c.data().equals(d)


def test_secondary_axis_names_follow_routed_measures():
    d=pl.DataFrame({'x':['a','b'],'amount':[1.,2.],'rate':[.1,.2]})
    c=pe.Lines(d,x='x',y=['amount','rate'],y_axis=[0,1])
    assert [a['name'] for a in c.option['yAxis']]==['amount','rate']
    assert c.data().equals(d)
