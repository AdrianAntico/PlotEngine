"""Real browser drives the session while Python asserts actual ACKs."""
import sys,json,time,threading
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import polars as pl
import visualization_intelligence as vi
vi.configure(trust=True)
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
d=pl.DataFrame({'x':['a','b'],'id':['a','b'],'y':[1.,1.+2**-52],'z':[3.,4.]})
def bars(data=d,**kw):return vi.Bars(data,'x','y',keys='id',selection_group='linked',native={'animation':False},on_click=vi.JS('function(){window.pythonClicks=(window.pythonClicks||0)+1;}'),**kw)
frames=pl.DataFrame({'t':[0,3,11],'id':['a']*3,'value':[1.,2.,3.]})
chart=vi.Display(bars(),bars(),vi.Evolution(frames,'id','value',time='t',keys='id',type='bar',native={'animation':False}),columns=2)
checks=[];events=[]
with chart.serve(port=8000,host='0.0.0.0') as live:
    live.on('click',lambda e:events.append(e));live.on('viSelection',lambda e:events.append(e))
    (out/'live-url.txt').write_text(live.url,encoding='utf-8');print(live.url,flush=True)
    initial=live.wait_ready(timeout=180);ident=initial['chart_id'];live.wait_ready(index=1,timeout=30)
    def check(name,ok):
        checks.append({'name':name,'pass':bool(ok)})
        if not ok:raise AssertionError(name)
    a=live.update(bars(d.with_columns(pl.lit(7.).alias('y'))),index=0);check('actual Python update reuses mounted browser engine',a['chart_id']==ident)
    paint=live.wait_painted(a);check('completed paint is distinct and acknowledged',paint['stage']=='render_finished')
    state=live.state(include_option=True);check('actual updated column values',state['option']['dataset'][0]['source']['y']==[7.,7.])
    key=state['option']['dataset'][0]['source']['.vi_selection_key'][0]
    live.select([key]);linked=live.state(index=1);check('selection links supplied string identities',key in linked['selection']['active'])
    # Same engine gains and removes a series through ordinary high-level updates.
    c=vi.Bars(d,'x',['y','z'],keys='id',selection_group='linked',native={'animation':False})
    live.update(c);check('series addition',len(live.state(include_option=True)['option']['series'])==2)
    live.update(bars());check('series removal and selection preservation',len(live.state(include_option=True)['option']['series'])==1 and key in live.state()['selection']['active'])
    # Interleaved synchronous callers use one bounded command queue and actual ACKs.
    def update(i):return live.update(bars(d.with_columns(pl.lit(float(i)).alias('y'))),index=i%2)
    with ThreadPoolExecutor(max_workers=2) as pool:receipts=list(pool.map(update,range(10,30)))
    check('twenty concurrent requests retain engine identities',all(r['chart_id'] in {ident,linked['chart_id']} for r in receipts))
    live.update_many({0:bars(),1:bars()});check('coordinated update preserves both mounted instances',live.state()['chart_id']==ident and live.state(index=1)['chart_id']==linked['chart_id'])
    live.seek(3,index=2);state=live.state(index=2,include_option=True);check('Python frame navigation uses exact irregular supplied time',state['playback']['index']==3 and state['playback']['navigation']['time']=='11')
    live.play(index=2,interval=200,loop=True);live.pause(index=2);check('Python play pause',live.state(index=2)['playback']['playing'] is False)
    restyled=vi.Evolution(frames,'id','value',time='t',keys='id',type='bar',native={'animation':False}).customize(title='Future live style',font_size=19)
    live.update(restyled,index=2);live.seek(2,index=2)
    sent=[];original_send=live._send
    def spy(op,**fields):
        from visualization_intelligence.core import dumps
        wire={k:v for k,v in fields.items() if not k.startswith('_')}
        sent.append({'op':op,'bytes':len(dumps(wire).encode('utf-8')),'has_chart':('chart' in wire)})
        return original_send(op,**fields)
    live._send=spy
    live.customize(index=2,title='Tiny future style',font_size=21)
    live.customize(index=0,font_size=18,labels=True)
    live._send=original_send
    before_mode=live.state()['chart_id'];live.customize(index=0,design=vi.design(mode='dark'))
    mode=live.state(include_option=True)
    check('live semantic appearance changes without reinitializing engine',mode['chart_id']==before_mode and mode['option']['backgroundColor']=='#0f172a')
    live.customize(index=0,design=vi.design(mode='light'))
    check('live presentation sends small patches without frame or data retransmission',all(not r['has_chart'] and r['bytes']<2000 for r in sent))
    check('live ordinary style retains known supplied metadata',live.state()['metadata_status']=='current')
    (out/'style-messages.json').write_text(json.dumps(sent,indent=2),encoding='utf-8')
    current=live.state(index=2,include_option=True)
    check('live frame restyling reaches future supplied frames',current['option']['title'][0]['text']=='Tiny future style' and current['metadata']['frame']['key']['t']==3)
    live.update_many({0:bars(),2:restyled});live.seek(3,index=2)
    check('coordinated update registers frame lifecycle',live.state(index=2,include_option=True)['option']['title'][0]['text']=='Future live style')
    raw=vi.Chart({'animation':False,'xAxis':{'type':'value'},'yAxis':{'type':'value'},'series':[{'type':'scatter','data':[[1,2]]}]})
    live.update(raw,index=1);check('unannotated native update does not invent known metadata',live.state(index=1)['metadata_status']=='unknown');live.append_data({'seriesIndex':0,'data':[[3,4]]},index=1)
    check('native appendData on supported inline scatter',len(live.state(index=1,include_option=True)['option']['series'][0]['data'])==2)
    live.dispatch_action({'type':'highlight','seriesIndex':0,'dataIndex':0},index=1)
    check('native dispatchAction remains public',live.state(index=1)['chart_id']==linked['chart_id'])
    try:live.append_data({'seriesIndex':0,'data':[[1,2]]},index=0)
    except vi.VIError:check('unsupported dataset append explicitly refuses',True)
    else:check('unsupported dataset append explicitly refuses',False)
    try:live.state(timeout=0)
    except TimeoutError:
        expired=live._sequence
        live.state()
        check('late ACK does not change a prior timeout into success',live.receipt(expired)['late'] is True)
    else:check('late ACK does not change a prior timeout into success',False)
    try:live.update(vi.Chart({'series':[]},controls={'renderer':'svg'}),index=1)
    except vi.VIError:check('unsupported renderer-init change refuses without replacing engine',live.state(index=1)['chart_id']==linked['chart_id'])
    else:check('unsupported renderer-init change refuses without replacing engine',False)
    live.update(raw,index=1);live.append_data({'seriesIndex':0,'data':[[3,4]]},index=1)
    check('valid update recovers after renderer refusal',live.state(index=1)['status']=='applied')
    # The browser harness supplies one real click after these commands.
    (out/'await-click').write_text('ready')
    limit=time.monotonic()+60
    while not any(e['event']=='click' for e in events) and time.monotonic()<limit:time.sleep(.05)
    check('Python receives real browser click',any(e['event']=='click' for e in events))
    check('Python receives linked selection event',any(e['event']=='viSelection' for e in events))
    check('callback errors bounded and empty',not live.callback_errors)
    (out/'live-results.json').write_text(json.dumps({'checks':checks,'pass':all(c['pass'] for c in checks),'events':events,'initial_engine':ident},indent=2),encoding='utf-8')
