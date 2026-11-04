# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.experience import Display as _engine_Display
from plotengine.charts import Lines as _engine_Lines
from plotengine._data import VIError as _engine_VIError
import json,re,time
from concurrent.futures import ThreadPoolExecutor
from urllib.request import Request,urlopen
from urllib.error import HTTPError
import pytest
import polars as pl

from test_live_ordering import command

def point(y):return _engine_Lines(pl.DataFrame({'x':[1.],'y':[y]}),'x','y',native={'animation':False})
def document(live):
    with urlopen(live.url,timeout=3) as response:html=response.read().decode()
    return json.loads(re.search(r'id="vi-python-data">(.*?)</script>',html,re.S).group(1))
def post(url,value):
    with urlopen(Request(url,data=json.dumps(value).encode(),headers={'Content-Type':'application/json'}),timeout=3) as response:return json.load(response)
def ack(live,cmd,indices):
    states=[dict(index=i,state=dict(index=i,chart_id='engine-'+str(i),revision=cmd['sequence'],status='applied',stage='render_finished')) for i in indices]
    state=dict(states[0]['state'],outputs=states) if len(indices)>1 else states[0]['state']
    post(live.url+'ack',dict(sequence=cmd['sequence'],ok=True,state=state));return state

def test_display_update_uses_existing_batch_and_snapshot_and_refresh():
    original=_engine_Display(point(0),point(1),titles=['Left','Right'])
    changed=original._replace_data(pl.DataFrame({'x':[1.],'y':[9.]}))
    with original.serve() as live,ThreadPoolExecutor(max_workers=1) as pool:
        initial=document(live);generation=live._page_generation
        call=pool.submit(live._replace_chart,changed)
        cmd=command(live);assert cmd['op']=='many' and [v['index'] for v in cmd['charts']]==[0,1]
        with pytest.raises(_engine_VIError,match='VI_SNAPSHOT_PENDING'):live.snapshot()
        with pytest.raises(HTTPError) as pending:document(live)
        assert pending.value.code==409 and live._page_generation==generation
        receipt=ack(live,cmd,[0,1]);assert call.result(timeout=3)==receipt
        snapshot=live.snapshot();assert all(c.option['dataset'][0]['source']['y']==[9.] for c in snapshot.charts)
        refreshed=document(live)
        assert all(c['value']['option']['dataset'][0]['source']['y']==[9.] for c in refreshed['charts'])
        assert refreshed['live']!=initial['live']
        with pytest.raises(_engine_VIError,match='VI_DISPLAY_LAYOUT'):live._replace_chart(_engine_Display(point(3),point(4),columns=1))
        assert live._sequence==cmd['sequence'] and not live._inflight

def test_old_page_long_poll_and_callbacks_are_superseded_without_consuming_command():
    with point(0).serve() as live,ThreadPoolExecutor(max_workers=2) as pool:
        first=document(live);old=live.url.split('/'+live._token)[0]+first['live']
        oldpoll=pool.submit(urlopen,old+'/events',timeout=3)
        # The old request may enter before or after refresh; both must refuse.
        second=document(live);assert second['live']!=first['live']
        with pytest.raises(HTTPError) as obsolete:oldpoll.result(timeout=3)
        assert obsolete.value.code==410
        with pytest.raises(HTTPError) as callback:post(old+'/event',{'event':'click','value':9})
        assert callback.value.code==410
        call=pool.submit(live._replace_chart,point(9))
        cmd=command(live);ack(live,cmd,[0]);call.result(timeout=3)
        assert live.snapshot().option['dataset'][0]['source']['y']==[9.]

def test_unknown_context_refuses_snapshot_and_reload_without_relabeling_authored_data():
    with point(0).serve() as live,ThreadPoolExecutor(max_workers=1) as pool:
        document(live)
        call=pool.submit(live._patch_native,{'series':[]});cmd=command(live);ack(live,cmd,[0]);call.result(timeout=3)
        with pytest.raises(_engine_VIError,match='VI_SNAPSHOT_CONTEXT'):live.snapshot()
        with pytest.raises(HTTPError) as refused:document(live)
        assert refused.value.code==409 and 'VI_RELOAD_CONTEXT' in refused.value.read().decode()
        restored=pool.submit(live._replace_chart,point(7));cmd=command(live);ack(live,cmd,[0]);restored.result(timeout=3)
        assert document(live)['charts'][0]['value']['option']['dataset'][0]['source']['y']==[7.]

def test_initial_document_can_mount_while_first_update_is_already_admitted():
    with point(0).serve() as live,ThreadPoolExecutor(max_workers=1) as pool:
        call=pool.submit(live._replace_chart,point(5));cmd=command(live)
        assert document(live)['charts'][0]['value']['option']['dataset'][0]['source']['y']==[0.]
        ack(live,cmd,[0]);call.result(timeout=3)
        assert live.snapshot().option['dataset'][0]['source']['y']==[5.]
