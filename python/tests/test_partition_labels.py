import inspect
from datetime import date, datetime, timezone
import polars as pl
import pytest
import plotengine as pe
from plotengine.display import html_document

def supplied():return pl.DataFrame({'x':[1,2,1,2],'y':[-0.,1.0000000000000002,3.,4.],'lab':['Lab X','Lab X','Lab Y','Lab Y']})

@pytest.mark.parametrize('family',['Lines','Areas','Bars','Points'])
def test_external_headers_preserve_native_title_subtitle_and_values(family,tmp_path):
    d=supplied();params=pe.TitleParams(text='Summaries',subtext='Quarterly distribution')
    c=getattr(pe,family)(d,'x','y',group='lab',TitleParams=params,DisplayParams=pe.DisplayParams(type='grid'))
    assert c.partitioned and c.titles==['Lab X','Lab Y']
    for i,ch in enumerate(c.charts):
        assert ch.option['title']['text']=='Summaries' and ch.option['title']['subtext']=='Quarterly distribution'
        assert ch.data().equals(d.filter(pl.col('lab')==c.titles[i]))
    h=html_document(c);assert h.count('class="vi-partition-header"')==2 and 'aria-labelledby="vi-panel-0-0-group"' in h
    pe.Save(c,tmp_path/(family+'.pe'));o=pe.Open(tmp_path/(family+'.pe'));assert o.partitioned and o.titles==c.titles
    changed=pe.Update(o,view=0,TitleParams=pe.TitleParams(text='Revised'));assert changed.partitioned and changed.titles==c.titles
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

def sales():
    return pl.DataFrame({'month':['Jan','Feb'],'amount':[1.0,2.0],'plan':[3.0,4.0]})

def _headers(html):
    return [line for line in html.split('<h3 class="vi-partition-header"')[1:]]

def test_display_titles_are_panel_headers_and_leave_chart_titles(tmp_path):
    frame=sales()
    bare_line=pe.Lines(frame,x='month',y='amount')
    bare_bars=pe.Bars(frame,x='month',y='plan')
    titled=pe.Lines(frame,x='month',y='amount',TitleParams=pe.TitleParams(text='Monthly takings'))
    neither=pe.Display([bare_line,bare_bars],columns=2)
    assert not neither.partitioned
    assert 'class="vi-partition-header"' not in html_document(neither)
    assert pe.PlotOption(neither)[0]['title']['text']==pe.PlotOption(bare_line)['title']['text']
    chart_only=pe.Display([titled,bare_bars],columns=1)
    assert not chart_only.partitioned
    assert pe.PlotOption(chart_only)[0]['title']['text']=='Monthly takings'
    assert 'class="vi-partition-header"' not in html_document(chart_only)
    headers=pe.Display([bare_line,bare_bars],columns=2,titles=['Takings','Plan'])
    assert headers.partitioned and headers.titles==['Takings','Plan']
    assert pe.PlotOption(headers)[0]['title']['text']==pe.PlotOption(bare_line)['title']['text']
    assert pe.PlotOption(headers)[1]['title']['text']==pe.PlotOption(bare_bars)['title']['text']
    page=html_document(headers)
    assert page.count('>Takings</h3>')==1 and page.count('>Plan</h3>')==1
    assert page.count('class="vi-partition-header"')==2
    both=pe.Display(
        [pe.Lines(frame,x='month',y='amount',TitleParams=pe.TitleParams(text='Takings')),
         pe.Bars(frame,x='month',y='plan',TitleParams=pe.TitleParams(text='Plan'))],
        columns=2,titles=['Takings','Plan'])
    assert pe.PlotOption(both)[0]['title']['text']=='Takings'
    assert html_document(both).count('>Takings</h3>')==1
    named=pe.Display(
        {'main':titled,'side':pe.Bars(frame,x='month',y='plan',TitleParams=pe.TitleParams(text='Monthly plan'))},
        layout=['main main side'],widths=[1,1,1],titles=['Counter','Target'])
    assert named.ids==['main','side'] and named.titles==['Counter','Target']
    assert pe.PlotOption(named)[0]['title']['text']=='Monthly takings'
    nested_child=pe.Display([bare_line,bare_bars],columns=1,titles=['Inner amount','Inner plan'])
    nested=pe.Display([nested_child,titled],columns=2,titles=['Nest','Chart'])
    nested_html=html_document(nested)
    for label in ('Nest','Chart','Inner amount','Inner plan'):
        assert nested_html.count('>'+label+'</h3>')==1
    assert pe.PlotOption(pe.PlotOption(nested)[1] if False else nested.charts[1])['title']['text']=='Monthly takings'
    edited=pe.Update(named,view='Counter',TitleParams=pe.TitleParams(text='Revised takings'))
    assert edited.titles==['Counter','Target']
    assert pe.PlotOption(edited)[0]['title']['text']=='Revised takings'
    assert pe.PlotOption(edited)[1]['title']['text']=='Monthly plan'
    pe.Save(headers,tmp_path/'headers.pe')
    opened=pe.Open(tmp_path/'headers.pe')
    assert opened.partitioned and opened.titles==['Takings','Plan']
    assert 'class="vi-partition-header"' in html_document(opened)
    grouped=pe.Lines(pl.DataFrame({'month':['Jan','Feb','Jan','Feb'],'amount':[1.,2.,3.,4.],'shop':['North','North','East','East']}),x='month',y='amount',group='shop',DisplayParams=pe.DisplayParams(type='grid'))
    group_html=html_document(grouped)
    group_attrs=group_html.split('class="vi-partition-header"',1)[1].split('>',1)[0]
    display_attrs=page.split('class="vi-partition-header"',1)[1].split('>',1)[0]
    assert group_attrs==display_attrs==' id="vi-panel-0-0-group" dir="auto"'
    rule='.vi-partition-header{'
    assert group_html.split(rule,1)[1].split('}',1)[0]==page.split(rule,1)[1].split('}',1)[0]
    assert '@container' in page and 'max-width:560px' in page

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
