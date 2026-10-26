"""Optional local Python HTTP transport to the existing public VI live bridge.

No R, Shiny, web framework or notebook kernel extension is involved. Receipts
refer to actual browser application, never merely to a Python object edit.
"""
from __future__ import annotations
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
from threading import Thread,Condition
from queue import Queue,Empty
from secrets import token_urlsafe
import json,time
from typing import Any,Callable
from .core import Chart,dumps
from .display import _document,chart_payload
from ._data import VIError

class LiveSession:
    def __init__(self,chart: Chart,*,port: int=0,host: str='127.0.0.1'):
        self.chart=chart;self._token=token_urlsafe(24);self._cv=Condition();self._commands=Queue(maxsize=256)
        self._sequence=0;self._acks={};self._ready={};self._callbacks={};self.callback_errors=[];self._closed=False
        owner=self
        class Handler(BaseHTTPRequestHandler):
            def log_message(self,*args):pass
            def reply(self,status,data,kind='application/json'):
                body=data.encode('utf-8') if isinstance(data,str) else dumps(data).encode('utf-8')
                self.send_response(status);self.send_header('Content-Type',kind+'; charset=utf-8');self.send_header('Content-Length',str(len(body)));self.send_header('Cache-Control','no-store');self.end_headers()
                try:self.wfile.write(body)
                except (BrokenPipeError,ConnectionResetError):pass
            def valid(self):return self.path.startswith('/'+owner._token+'/')
            def do_GET(self):
                if self.path=='/'+owner._token+'/':return self.reply(200,_document(chart,live='/'+owner._token)[0],'text/html')
                if not self.valid():return self.reply(404,{})
                if self.path.endswith('/events'):
                    if owner._closed:return self.reply(410,{})
                    try:command=owner._commands.get(timeout=10)
                    except Empty:return self.reply(200,[])
                    if command is None:return self.reply(410,{})
                    return self.reply(200,[command])
                return self.reply(404,{})
            def do_POST(self):
                if not self.valid():return self.reply(404,{})
                origin=self.headers.get('Origin')
                if origin and origin!='http://'+self.headers.get('Host',''):return self.reply(403,{})
                try:
                    length=int(self.headers.get('Content-Length','0'))
                    if length>16*1024*1024:return self.reply(413,{})
                    data=json.loads(self.rfile.read(length))
                except (ValueError,TypeError):return self.reply(400,{})
                kind=self.path.rsplit('/',1)[-1]
                with owner._cv:
                    if kind=='ready':owner._ready[data['index']]=data['state']
                    elif kind=='ack':
                        seq=data.get('sequence')
                        if not isinstance(seq,int) or seq<1 or seq>owner._sequence:return self.reply(400,{})
                        owner._acks[seq]=data
                        # Retain bounded receipts; timed-out callers may still inspect
                        # a late ACK but it never becomes a prior timeout success.
                        while len(owner._acks)>256:owner._acks.pop(next(iter(owner._acks)))
                    elif kind=='event':
                        for callback in owner._callbacks.get(data.get('event'),[]):
                            Thread(target=owner._event,args=(callback,data),daemon=True).start()
                    else:return self.reply(404,{})
                    owner._cv.notify_all()
                return self.reply(200,{'ok':True})
        self._server=ThreadingHTTPServer((host,port),Handler);self._server.daemon_threads=True
        self.url=f'http://127.0.0.1:{self._server.server_port}/{self._token}/'
        self._thread=Thread(target=self._server.serve_forever,daemon=True);self._thread.start()
    def _event(self,callback,data):
        try:callback(data)
        except Exception as e:self.callback_errors.append(str(e));self.callback_errors=self.callback_errors[-100:]
    def on(self,event: str,callback: Callable) -> 'LiveSession':
        if event not in ('click','viSelection'):raise VIError('VI_EVENT: Python forwarding currently supports click and viSelection; use vi.JS for other events')
        self._callbacks.setdefault(event,[]).append(callback);return self
    def wait_ready(self,timeout: float=10,index: int=0) -> dict:
        end=time.monotonic()+timeout
        with self._cv:
            while index not in self._ready:
                if self._closed:raise RuntimeError('VI_CLOSED: session closed')
                remaining=end-time.monotonic()
                if remaining<=0:raise TimeoutError('VI_TIMEOUT: no mounted browser instance acknowledged')
                self._cv.wait(remaining)
            return self._ready[index]
    def _send(self,op: str,*,index: int=0,timeout: float=10,**values) -> dict:
        with self._cv:
            if self._closed:raise RuntimeError('VI_CLOSED: session closed')
            self._sequence+=1;seq=self._sequence
            command=dict(op=op,index=index,sequence=seq,**values)
            try:self._commands.put_nowait(command)
            except Exception as e:raise RuntimeError('VI_QUEUE: pending command limit reached') from e
            end=time.monotonic()+timeout
            while seq not in self._acks:
                if self._closed:raise RuntimeError('VI_CLOSED: session closed')
                remaining=end-time.monotonic()
                if remaining<=0:raise TimeoutError(f'VI_TIMEOUT: request {seq} unacknowledged; browser may apply it later')
                self._cv.wait(remaining)
            ack=self._acks[seq]
            if not ack['ok']:raise VIError('VI_BROWSER: '+str(ack.get('error') or ack.get('state',{}).get('error')))
            return ack['state']
    def update(self,chart: Chart,*,index: int=0,timeout: float=10) -> dict:
        return self._send('chart',index=index,timeout=timeout,chart=chart_payload(chart))
    def update_many(self,charts: dict[int,Chart],*,timeout: float=10) -> dict:
        return self._send('many',timeout=timeout,charts=[dict(index=i,chart=chart_payload(c)) for i,c in charts.items()])
    def state(self,*,index: int=0,include_option: bool=False,timeout: float=10) -> dict:
        return self._send('state',index=index,timeout=timeout,include_option=include_option)
    def patch(self,option: dict,*,index: int=0,settings: dict | None=None,timeout: float=10) -> dict:
        return self._send('patch',index=index,option=option,settings=settings or {},timeout=timeout)
    def append_data(self,params: dict,*,index: int=0,timeout: float=10) -> dict:
        return self._send('append',index=index,params=params,timeout=timeout)
    def dispatch_action(self,action: dict,*,index: int=0,timeout: float=10) -> dict:
        return self._send('action',index=index,action=action,timeout=timeout)
    def seek(self,frame: int,*,index: int=0,timeout: float=10) -> dict:
        return self._send('seek',index=index,frame=frame,timeout=timeout)
    def play(self,*,index: int=0,interval: int=1000,loop: bool=False,timeout: float=10) -> dict:
        return self._send('play',index=index,settings=dict(interval=interval,loop=loop),timeout=timeout)
    def pause(self,*,index: int=0,timeout: float=10) -> dict:return self._send('pause',index=index,timeout=timeout)
    def select(self,keys: list[str],*,index: int=0,replace: bool=True,timeout: float=10) -> dict:
        return self._send('select',index=index,keys=keys,settings=dict(replace=replace),timeout=timeout)
    def show(self):
        import webbrowser
        webbrowser.open(self.url)
    def close(self):
        if self._closed:return
        with self._cv:self._closed=True;self._cv.notify_all()
        try:self._commands.put_nowait(None)
        except Exception:pass
        self._server.shutdown();self._server.server_close();self._thread.join(timeout=2)
    def __enter__(self):return self
    def __exit__(self,*args):self.close()
