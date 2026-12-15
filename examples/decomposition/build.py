"""Build from day.csv with installed plotengine[connected] and numpy."""
import json, sys, calendar, re
from pathlib import Path
import numpy as np
import polars as pl
import plotengine as pe
import tableengine as te
import textengine as tx
import diagramengine as de

here=Path(__file__).resolve().parent
out=Path(sys.argv[1]).resolve()
out.parent.mkdir(parents=True,exist_ok=True)
data=pl.read_csv(here/'day.csv')
assert data.height==731 and (data['casual']+data['registered']).equals(data['cnt'])
def col(k): return data[k].to_numpy()
names=['Temperature','Humidity','Wind','Weather','Workday','Workday heat','Saturday','Sunday','Trend','Winter cycle','Summer cycle','Heat curve']
units=['normalized','%','normalized','code 1–3','0 or 1','normalized','0 or 1','0 or 1','days','cosine','sine','squared distance']
t=col('temp')
phase=2*np.pi*(col('instant')-1)/365.25
X=np.column_stack([t,100*col('hum'),col('windspeed'),col('weathersit'),col('workingday'),t*col('workingday'),col('weekday')==6,col('weekday')==0,col('instant'),np.cos(phase),np.sin(phase),(t-.5)**2])
cut=547
Z=(X-X[:cut].mean(0))/X[:cut].std(0)
# Holiday is redundant given workday and weekend indicators in the training data.
assert np.linalg.matrix_rank(Z[:cut])==len(names)
_,s,V=np.linalg.svd(Z[:cut],full_matrices=False)
V*=np.sign(V[np.arange(len(V)),abs(V).argmax(1)])[:,None]
P=Z@V.T
Y=np.column_stack([col('cnt'),col('registered'),col('casual')])
base=Y[:cut].mean(0)
B=np.linalg.lstsq(Z[:cut],Y[:cut]-base,rcond=None)[0]
fit=base+Z@B
assert np.allclose(fit[:,0],fit[:,1:].sum(1))
rows=[]
for i,r in enumerate(data.to_dicts()):
    if i<cut: continue
    rows.append(dict(Date=r['dteday'],Month=calendar.month_abbr[r['mnth']],Day='Workday' if r['workingday'] else 'Other',
        Weather=['Clear','Mist','Rain / snow'][r['weathersit']-1],Actual=r['cnt'],Member=r['registered'],Casual=r['casual'],
        Estimate=round(fit[i,0],3),Prior=int(Y[i-7,0]),Error=round(Y[i,0]-fit[i,0],3),
        x=X[i].tolist(),z=Z[i].tolist(),pc=P[i].tolist()))
print(len(rows),base,abs(Y[cut:,0]-fit[cut:,0]).mean(),abs(Y[cut:,0]-Y[cut-7:-7,0]).mean(),flush=True)
db=dict(rows=rows,base=base.tolist(),names=names,units=units,b=B.tolist(),v=V.tolist(),
        variance=(100*s**2/(s@s)).tolist(),mean=X[:cut].mean(0).tolist(),sd=X[:cut].std(0).tolist())
# Public PlotOption output supplies chart structures. Data and palette change in the browser.
db['plots']={}
for fn in [pe.Bars,pe.Lines,pe.Points]:
    f=pl.DataFrame({'Key':X[cut:,0] if fn==pe.Points else col('dteday')[cut:],'Value':col('cnt')[cut:]})
    opt=pe.PlotOption(fn(f,'Key','Value',animation=False))
    db['plots'][opt['series'][0]['type']]={key:opt[key] for key in ('series','xAxis','yAxis')}

notes=[
('Rider mix','Member rides','Casual rides','Count each ride once. Membership is an observed split.'),
('Model estimate','Training mean','Signed effects','Sum the standardized contributions and the intercept.'),
('Remaining gap','Observed rides','Less estimate','Positive errors mean that the model underestimated volume.'),
('Pilot economics','Added rides','Pilot cost','Use a randomized pilot before committing spend.'),
('Rider share','Casual %','Member %','Each day has equal weight in the chart. The executive share weights individual rides.'),
('Feature value','Center and scale','Apply weight','Each contribution compares the day to the training mean.'),
('Shared signal','Weather inputs','Calendar inputs','Correlated inputs can exchange coefficient weight.'),
('Training matrix','Standardize','Rotate axes','PCA uses no ride counts and no test dates.'),
('New day','Frozen axes','Project scores','The selected period cannot change component weights.'),
('Scorecard','Weather model','Seven-day lag','The weather model sees realized conditions. The lag needs only history.'),
('Observed weather','Humidity %','Temperature','Temperature uses the supplied normalized scale.'),
('Interpretation','Observed input','Assumed action','Record what was measured separately from what could be changed.')]
fields=['Date','Month','Day','Weather','Actual','Member','Casual','Estimate','Prior','Error']
from functools import lru_cache


@lru_cache(maxsize=30)
def explanation(message):
    return tx.Text(tx.Heading('{{sum:Actual}} rides on {{count}} days',level=2),
        tx.Paragraph(message),tx.Paragraph('Search the records below to narrow this evidence panel.'),
        ThemeParams=tx.ThemeParams(mode='ink'),TypographyParams=tx.TypographyParams(font_family='sans-serif'))


def board(i):
    if i<12:
        extra=['Effect','Input']
        label=names[i]+' · daily effect'
        message=(names[i], 'Input − mean', 'Weight × z',notes[5][3])
    elif i<24:
        extra=['Score']
        label='PC'+str(i-11)+' · daily projection'
        message=('PC '+str(i-11)+' score',names[int(abs(V[i-12]).argmax())], 'Other 11 terms',notes[7+i%2][3])
    else:
        label=['Rider split','Fitted split','Baseline gap','Forecast misses','Weather slice','Casual share'][i-24]
        message=notes[[0,1,2,9,10,4][i-24]]
    records=[]
    for r in rows:
        row={n:r[n] for n in fields}
        if i<12: row.update(Input=r['x'][i],Effect=r['z'][i]*B[i,0])
        elif i<24: row.update(Score=r['pc'][i-12])
        else:
            extra=[['Member','Casual'],['FitMember','FitCasual'],['VsMean','Unexplained'],['Absolute','LagMiss'],['Humidity','Temp'],['CasualPct','MemberPct']][i-24]
            pred=base+np.array(r['z'])@B
            row.update(zip(extra,[[r['Member'],r['Casual']],pred[1:].tolist(),[r['Actual']-base[0],r['Error']],[abs(r['Error']),abs(r['Actual']-r['Prior'])],[r['x'][1],r['x'][0]],[100*r['Casual']/r['Actual'],100*r['Member']/r['Actual']]][i-24]))
        records.append(row)
    frame=pl.DataFrame(records).select(list(dict.fromkeys(['Day','Date',*extra,'Actual','Estimate','Error','Prior','Member','Casual','Weather','Month'])))
    grid=te.Table(frame,ColumnStyleParams=te.ColumnStyleParams(extra+['Estimate','Error'],digits=3,minWidth=125,align='right'))
    measure=extra[0]
    bars=[pe.Bars(frame.group_by(field,maintain_order=True).agg(pl.col(measure).mean()),field,measure,
        animation=False, LabelParams=pe.LabelParams(show=False),TitleParams=pe.TitleParams(show=False),ToolboxParams=pe.ToolboxParams(show=False),
        DataZoomParams=pe.DataZoomParams(SliderZoomParams=pe.SliderZoomParams(show=False))) for field in ['Day','Month','Weather']]
    text=explanation(message[3])
    nodes=[de.Node(key,title,NodeParams=de.NodeParams(x=x,y=y,width=195,height=62)) for key,title,x,y in
        [('a',message[0],0,85),('b',message[1],260,15),('c',message[2],260,155)]]
    diagram=de.Diagram(nodes,[de.Edge('ab','a','b'),de.Edge('ac','a','c')],title=message[0],ThemeParams=de.ThemeParams(mode='ink'))
    return label,pe.Display([*bars,text,diagram,grid],kind='board',columns=2,link_by=['Day','Month','Weather'],link_aggregate='mean',link_selection='multiple',
        titles=['Mean '+measure+' by '+key for key in ('day type','month','weather')]+['Reading the records','Calculation',label])
# Pool exact repeated lines, including minified scripts in the sandboxed readers.
pool={}
layouts={}
def pack(mount):
    record=json.loads(mount["json"])
    # Keep sandbox attributes intact. Load the reader document via srcdoc after
    # mounting so the outer HTML parser does not decode megabytes of attributes.
    readers=[]
    for document in mount["documents"]:
        if len(readers)==2:
            # Use TableEngine's semantic alignment class instead of positions
            # that become stale when a column moves.
            document,count=re.subn(r'(?m)^(?:\.te-cell-\d+\{text-align:right\})+$',
                                   '.te-grid-host .te-align-right{text-align:right}',document)
            assert count==1
        readers.append([pool.setdefault(x,len(pool)) for x in document.splitlines(keepends=True)])
    assert len(readers)==3
    # Match the complete immutable shell. Only documents, labels and measure
    # values may vary. An unfamiliar schema always gets a new mount.
    list_pool=list(pool)
    skeleton=[]
    slots=[]
    for parts in readers:
        shell=[]
        for index in parts:
            line=list_pool[index]
            m=None if not line.startswith(("</script><div data-","<script type=")) else re.search(r'<script type="application/json" (?:data-[td]e-value|id="te-grid-payload")>(\{.*?\})</script>',line)
            if m:
                # Browser string offsets count UTF-16 units, including surrogate pairs.
                slots.append((index,len(line[:m.start(1)].encode('utf-16-le'))//2,
                              len(line[:m.end(1)].encode('utf-16-le'))//2))
                if len(slots)==3:
                    table=json.loads(m[1])
                shell.append(line[:m.start(1)]+line[m.end(1):])
            else:
                if line.startswith('<div class="te-grid-host"'):
                    shell.append(re.sub(r'data-cols="[0-9]+"','',line))
                else:
                    shell.append(index)
        skeleton.append(shell)
    assert len(slots)==3
    skeleton.extend([{k:v for k,v in table.items() if k not in ('text','sort','columns')},
                     [table['text'][k] for k in ('Day','Month','Weather')]])
    charts=json.loads(json.dumps(record['charts']))
    for chart in charts:
        dataset=chart['value']['option']['dataset'][0]
        key,measure=dataset['dimensions']
        dataset['source'].pop(measure)
        # Only these single-measure bar selectors support rebinding.
        value=chart['value']
        option=value['option']
        series,=option['series']
        assert series['type']=='bar' and series['encode']=={'x':key,'y':measure}
        assert not value['evals'] and table['columns'][2]['id']==measure
        dataset['dimensions']=[key]
        for k in ('name','id','encode'):
            del series[k]
        del option['title']['text'],option['yAxis'][0]['name']
        del value['metadata']
    skeleton.append(charts)
    layout=re.sub(r'(?:aria-label|title)="[^"]*"|>[^<>]+</h3>', '',record['markup'])
    skeleton.append(layout)
    key=json.dumps(skeleton,sort_keys=True)
    return [record,readers,layouts.setdefault(key,len(layouts)),slots]
db['boards']=[]
for i in range(30):
    label,display=board(i)
    db['boards'].append([label,*pack(pe.Mount(display,separate_readers=True))])
    if i%5==0: print(i,len(pool),flush=True)
db['pool']=list(pool)
print('pool bytes',sum(map(len,pool)),flush=True)
# Carry runtime and redistribution notices from an ordinary full-board export.
from tempfile import TemporaryDirectory
with TemporaryDirectory() as tmp:
    html=pe.ExportApplication(display,Path(tmp)/'base.html','<!--plotengine-->').read_text(encoding='utf8')
    assets=html[html.index('<script>'):html.index('<script type="application/json">')]+html[html.index('<template data-pe-license='):]
template=(here/'desk.html').read_text(encoding='utf8')
from base64 import b64encode
from gzip import compress

def bundle(assets,db,template):
    # One local stream for trusted package scripts and the data dictionary.
    # Keep all licenses in the original inert HTML templates.
    scripts,notices=assets.split('<template data-pe-license=',1)
    parts=re.findall(r'<script>(.*?)</script>',scripts,re.S)
    assert ''.join('<script>'+part+'</script>' for part in parts)==scripts.strip()
    raw=json.dumps([parts,db['pool']],ensure_ascii=False,allow_nan=False,separators=(',',':')).encode()
    encoded=b64encode(compress(raw,compresslevel=1,mtime=0)).decode()
    db={k:v for k,v in db.items() if k!='pool'}
    start,end=template.split('<!--assets-->')
    end=end.replace('<!--analysis-->',json.dumps(db,ensure_ascii=False,allow_nan=False,separators=(',',':')).replace('<',r'\u003c'))
    return start+'<template data-pe-license='+notices+'<script id="bundle" type="application/octet-stream">'+encoded+'</script>'+end
out.write_text(bundle(assets,db,template),encoding='utf8')
print(out,out.stat().st_size)
