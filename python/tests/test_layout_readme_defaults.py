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
    c=pe.Lines(d,x='x',y='y',AxisParams=pe.AxisParams(axis='y',nameGap=91))
    a=c.option['yAxis'];a=a[0] if isinstance(a,list) else a
    assert a['nameGap']==91 and a['viLayoutOwned'] is True
    c=pe.Update(c,AxisParams=pe.AxisParams(axis='y',nameGap=31))
    a=c.option['yAxis'];a=a[0] if isinstance(a,list) else a
    assert a['nameGap']==31 and a['viLayoutOwned'] is True
    assert c.data().equals(d)


def test_secondary_axis_names_follow_routed_measures():
    d=pl.DataFrame({'x':['a','b'],'amount':[1.,2.],'rate':[.1,.2]})
    c=pe.Lines(d,x='x',y=['amount','rate'],y_axis=[0,1])
    assert [a['name'] for a in c.option['yAxis']]==['amount','rate']
    assert c.data().equals(d)

def test_explicit_heading_font_survives_generated_breakpoints_and_reopen(tmp_path):
    d=pl.DataFrame({'x':['a','b'],'y':[-0.,1.0000000000000002]})
    c=pe.Lines(d,x='x',y='y')
    c=pe.Update(c,TitleParams=pe.TitleParams(TextStyleParams=pe.TextStyleParams(fontSize=27)))
    assert 'media' not in c.to_spec().get('native',{})
    branches=[m for m in c.option.get('media',[]) if set(m.get('option',{}))=={'title'}]
    assert branches and all(m['option']['title']['textStyle']['fontSize']==27 for m in branches)
    path=tmp_path/'heading.pe'
    pe.Save(c,path)
    restored=pe.Open(path)
    assert restored.option['title']['textStyle']['fontSize']==27
    assert restored.data().equals(d)
