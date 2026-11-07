import inspect
from datetime import date, datetime, timezone
import polars as pl
import pytest
import plotengine as pe
from plotengine.display import html_document

def supplied():return pl.DataFrame({'x':[1,2,1,2],'y':[-0.,1.0000000000000002,3.,4.],'lab':['Lab X','Lab X','Lab Y','Lab Y']})

@pytest.mark.parametrize('family',['Lines','Areas','Bars','Points','GroupedBars','StackedBars','StackedAreas','StepLines','SmoothLines'])
def test_external_headers_preserve_native_title_subtitle_and_values(family,tmp_path):
    d=supplied();params=pe.TitleParams(text='Summaries',subtext='Quarterly distribution')
    c=getattr(pe,family)(d,'x','y',group='lab',TitleParams=params,DisplayParams=pe.DisplayParams(type='grid'))
    assert c.partitioned and c.titles==['Lab X','Lab Y']
    for i,ch in enumerate(c.charts):
        assert ch.option['title']['text']=='Summaries' and ch.option['title']['subtext']=='Quarterly distribution'
        assert ch.data().equals(d.filter(pl.col('lab')==c.titles[i]))
    h=html_document(c);assert h.count('class="vi-partition-header"')==2 and 'aria-labelledby="vi-panel-0-0-group"' in h
    pe.Save(c,tmp_path/(family+'.pe'));o=pe.Open(tmp_path/(family+'.pe'));assert o.partitioned and o.titles==c.titles
    changed=pe.Update(o,view=0,title='Revised');assert changed.partitioned and changed.titles==c.titles
    assert changed.charts[1] is o.charts[1] and pe.PlotOption(changed.charts[0])['title']['subtext']=='Quarterly distribution'
    assert pe.Update(changed,columns=1).partitioned
    assert pe.Update(changed,theme='editorial').partitioned

@pytest.mark.parametrize('family',['Boxes','Heatmap','Histogram','Forest'])
def test_non_cartesian_partitioned_families(family):
    base={'g':['Lab X','Lab Y']}
    if family=='Boxes':d=pl.DataFrame(dict(base,label=['a','b'],lower=[1.,2.],q1=[2.,3.],median=[3.,4.],q3=[4.,5.],upper=[5.,6.]));roles=dict(label='label',lower='lower',q1='q1',median='median',q3='q3',upper='upper')
    elif family=='Heatmap':d=pl.DataFrame(dict(base,x=['a','b'],y=['c','d'],v=[-0.,1.0000000000000002]));roles=dict(x='x',y='y',value='v')
    elif family=='Histogram':d=pl.DataFrame(dict(base,lower=[1.,2.],upper=[2.,3.],count=[2.,4.]));roles=dict(lower='lower',upper='upper',count='count')
    else:d=pl.DataFrame(dict(base,term=['a','b'],estimate=[1.,2.],lower=[0.,1.],upper=[2.,3.]));roles=dict(label='term',estimate='estimate',lower='lower',upper='upper')
    c=getattr(pe,family)(d,group='g',DisplayParams=pe.DisplayParams(type='grid'),TitleParams=pe.TitleParams(text='Summaries',subtext='Quarterly distribution'),**roles)
    assert c.partitioned and c.titles==['Lab X','Lab Y']
    for child in c.charts:
        independent=getattr(pe,family)(child.data(),TitleParams=pe.TitleParams(text='Summaries',subtext='Quarterly distribution'),**roles)
        assert child.option['title']['text']==independent.option['title']['text']
        assert child.option['title']['subtext']==independent.option['title']['subtext']

@pytest.mark.parametrize('mode',['tabs','sections'])
def test_existing_mode_labels_not_duplicated(mode,tmp_path):
    c=pe.Areas(supplied(),'x','y',group='lab',DisplayParams=pe.DisplayParams(type=mode),TitleParams=pe.TitleParams(text='Keep',subtext='Also keep'))
    h=html_document(c);assert 'vi-partition-header"' not in h
    assert c.titles==['Lab X','Lab Y']
    for x in c.charts:assert x.option['title']['text']=='Keep' and x.option['title']['subtext']=='Also keep'
    pe.Save(c,tmp_path/(mode+'.pe'));assert pe.Open(tmp_path/(mode+'.pe')).titles==c.titles

def test_standalone_and_single_have_no_facet_header():
    c=pe.Areas(supplied(),'x','y',group='lab');assert not hasattr(c,'partitioned')
    board=pe.Display([c,c]);assert not board.partitioned
    assert 'class="vi-partition-header"' not in html_document(board)
    assert 'partitioned' not in board.to_spec()['args']

@pytest.mark.parametrize('groups',[
    ['NA','None','<script> & \"'],['Long lab '+('\u6750\u6599\U0001f9ea '*30),'\u6771\u4eac','\u0645\u062e\u062a\u0628\u0631'],
    [1.,1.0000000000000002,2.], [date(2026,1,1),date(2026,1,2),date(2026,1,3)], [True,False,True]])
def test_supported_label_values_order_and_escaping(groups):
    d=pl.DataFrame({'x':[1,2,3],'y':[1.,2.,3.],'g':groups});c=pe.Lines(d,'x','y',group='g',DisplayParams=pe.DisplayParams(type='grid'))
    assert len(c.charts)==d['g'].n_unique()
    assert len(set(c.titles))==len(c.charts)
    for lab,child in zip(c.titles,c.charts):assert str(child.data()['g'][0])==lab or child.data().schema['g']==pl.Date
    assert '<script> &' not in html_document(c)

def test_missing_keys_refuse_and_literal_missing_names_remain_real_labels():
    d=pl.DataFrame({'x':[1,2],'y':[1.,2.],'g':['NA',None]})
    with pytest.raises(ValueError,match='group values'):pe.Lines(d,'x','y',group='g',DisplayParams=pe.DisplayParams(type='grid'))
    c=pe.Lines(d.fill_null('NA missing literal'),'x','y',group='g',DisplayParams=pe.DisplayParams(type='grid'));assert c.titles==['NA','NA missing literal']

def test_nanosecond_datetime_labels_do_not_collapse():
    d=pl.DataFrame({'x':[1,2],'y':[1.,2.],'g':pl.Series([1700000000000000000,1700000000000000001],dtype=pl.Datetime('ns'))})
    c=pe.Lines(d,'x','y',group='g',DisplayParams=pe.DisplayParams(type='grid'));assert len(set(c.titles))==2
