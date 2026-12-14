"""Optional local Python HTTP transport to the existing public VI live bridge.

No R, Shiny, web framework or notebook kernel extension is involved. Receipts
refer to actual browser application, never merely to a Python object edit.
"""
from __future__ import annotations
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
from threading import Thread,Condition,Lock
from queue import Queue,Empty
from secrets import token_urlsafe
import json,time
from copy import deepcopy, copy
from typing import Any,Callable
from types import MethodType,BuiltinMethodType
from .core import Chart,dumps,eval_paths,presentation_patch,_UNSET
from .display import _document,chart_payload
from ._data import VIError

def _flatten_charts(chart):
    from .experience import Composition
    return [leaf for child in chart.charts for leaf in _flatten_charts(child)] if isinstance(chart,Composition) else [chart]

def _layout_signature(chart):
    from .experience import Composition
    if isinstance(chart,Composition):
        return (chart.kind,chart.partitioned,chart.columns,tuple(chart.titles),chart.width,chart.height,chart.label,json.dumps(chart._placement_args,sort_keys=True),tuple(_layout_signature(c) for c in chart.charts))
    return ('chart',chart.width,chart.height)

def _retained_display(layout,leaves):
    from .experience import Composition
    iterator=iter(leaves)
    def replace(node):
        if not isinstance(node,Composition):return next(iterator)
        return Composition([replace(c) for c in node.charts],kind=node.kind,columns=node.columns,titles=node.titles,
                           width=node.width,height=node.height,label=node.label,partitioned=node.partitioned,**node._placement_args)
    return replace(layout)

class LiveSession:
    def __init__(self,chart: Chart,*,port: int=0,host: str='127.0.0.1'):
        from ._panels import ReaderPanel
        if any(isinstance(c, ReaderPanel) for c in _flatten_charts(chart)):
            raise VIError('VI_DISPLAY: mixed displays use Export or Mount. Live requires only charts.')
        self.chart=chart;self._token=token_urlsafe(24);self._cv=Condition();self._admission=Lock();self._commands=Queue(maxsize=256)
        self._event_queue=Queue(maxsize=64);self._event_threads=[]
        self._sequence=0;self._inflight=set();self._waiters={};self._acks={};self._expired={};self._ready={};self._callbacks={};self.callback_errors=[];self._closed=False
        self._templates=dict(enumerate(_flatten_charts(chart)));self._chart_count=len(self._templates)
        self._layout=_layout_signature(chart);self._page_generation=0;self._delivery=Lock()
        self._template_pending={};self._template_versions={};self._layout_updates={};self._layout_unknown=False
        owner=self
        class Handler(BaseHTTPRequestHandler):
            def log_message(self,*args):pass
            def reply(self,status,data,kind='application/json'):
                body=data.encode('utf-8') if isinstance(data,str) else dumps(data,host_trust=True).encode('utf-8')
                try:
                    self.send_response(status);self.send_header('Content-Type',kind+'; charset=utf-8');self.send_header('Content-Length',str(len(body)));self.send_header('Cache-Control','no-store');self.end_headers()
                    self.wfile.write(body);return True
                except OSError:return False
            def refuse_size(self,length):
                self.reply(413,{})
                # Closing with an unread ordinary upload races 413 delivery on
                # Windows. Discard bounded chunks after sending the refusal;
                # never parse the body or wait indefinitely for a slow sender.
                remaining=min(max(0,length),16*1024*1024);end=time.monotonic()+1
                try:
                    while remaining:
                        timeout=end-time.monotonic()
                        if timeout<=0:break
                        self.connection.settimeout(timeout)
                        chunk=self.rfile.read1(min(65536,remaining))
                        if not chunk:break
                        remaining-=len(chunk)
                except OSError:pass
            def valid(self):return self.path.startswith('/'+owner._token+'/')
            def generation(self):
                parts=self.path.strip('/').split('/')
                if len(parts)==2:return owner._page_generation  # Existing private HTTP clients.
                if len(parts)==3 and parts[1].isdigit():return int(parts[1])
                return None
            def do_GET(self):
                if owner._closed:return self.reply(410,{})
                if self.path=='/'+owner._token+'/':
                    # One active page consumes this session's existing queue.
                    # Refresh must not revive stale authored data or let an old
                    # abandoned long-poll take a new page's next command.
                    with owner._delivery:
                        with owner._cv:
                            if owner._page_generation and owner._inflight:
                                return self.reply(409,{'error':'VI_RELOAD_PENDING: wait for admitted operations to complete; timed-out operations may still apply'})
                            leaves=[owner._templates.get(i) for i in range(owner._chart_count)]
                            if any(c is None for c in leaves):return self.reply(409,{'error':'VI_RELOAD_CONTEXT: retained context unknown; supply a known update in the current page or start a new session'})
                            owner._page_generation+=1;generation=owner._page_generation;owner._ready.clear();owner._cv.notify_all()
                    html=_document(owner.chart,live='/'+owner._token+'/'+str(generation),leaf_overrides=leaves)[0]
                    return self.reply(200,html,'text/html')
                if not self.valid():return self.reply(404,{})
                if self.path.endswith('/events'):
                    generation=self.generation();end=time.monotonic()+10
                    while not owner._closed:
                        # Serialize only taking/delivering a ready command.
                        # Wait on the existing lifecycle condition outside the
                        # delivery lock so idle polls cannot starve refresh.
                        with owner._delivery:
                            if generation!=owner._page_generation:return self.reply(410,{'error':'VI_PAGE_SUPERSEDED'})
                            try:command=owner._commands.get_nowait()
                            except Empty:command=_UNSET
                            if command is not _UNSET:
                                if command is None:return self.reply(410,{})
                                self.connection.settimeout(5)
                                return self.reply(200,command)
                        with owner._cv:
                            remaining=end-time.monotonic()
                            if remaining<=0:return self.reply(200,[])
                            if generation==owner._page_generation and owner._commands.empty() and not owner._closed:
                                owner._cv.wait(remaining)
                    return self.reply(410,{})
                return self.reply(404,{})
            def do_POST(self):
                if owner._closed:return self.reply(410,{})
                if not self.valid():return self.reply(404,{})
                origin=self.headers.get('Origin')
                if origin and origin!='http://'+self.headers.get('Host',''):return self.reply(403,{})
                try:
                    length=int(self.headers.get('Content-Length','0'))
                    limit=1024*1024 if self.path.rsplit('/',1)[-1]=='event' else 16*1024*1024
                    if length<0 or length>limit:return self.refuse_size(length)
                    data=json.loads(self.rfile.read(length))
                    if not isinstance(data,dict):return self.reply(400,{})
                except (ValueError,TypeError):return self.reply(400,{})
                kind=self.path.rsplit('/',1)[-1]
                with owner._cv:
                    if self.generation()!=owner._page_generation:return self.reply(410,{'error':'VI_PAGE_SUPERSEDED'})
                    if kind=='ready':
                        index=data.get('index')
                        if not owner._valid_index(index) or not isinstance(data.get('state'),dict):
                            return self.reply(400,{'error':'VI_READY: mounted chart index and state object required'})
                        owner._ready[index]=data['state']
                    elif kind=='ack':
                        seq=data.get('sequence')
                        if type(seq) is not int or type(data.get('ok')) is not bool:return self.reply(400,{})
                        if ('state' in data or data['ok']) and not isinstance(data.get('state'),dict):return self.reply(400,{})
                        # A retried delivery cannot rewrite the first completion.
                        if seq in owner._acks or owner._waiters.get(seq):return self.reply(200,{'ok':True})
                        if seq not in owner._inflight:return self.reply(400,{})
                        owner._inflight.remove(seq)
                        data['late']=seq in owner._expired;owner._expired.pop(seq,None);owner._acks[seq]=data
                        if seq in owner._waiters:owner._waiters[seq].append(data)
                        owner._retain_ack(seq,data.get('ok') is True)
                        # Retain bounded receipts; timed-out callers may still inspect
                        # a late ACK but it never becomes a prior timeout success.
                        while len(owner._acks)>256:owner._acks.pop(next(iter(owner._acks)))
                    elif kind=='event':
                        event=data.get('event')
                        if not isinstance(event,str):return self.reply(400,{'error':'VI_EVENT: string event name required'})
                        if 'index' in data and not owner._valid_index(data['index']):
                            return self.reply(400,{'error':'VI_INDEX: mounted chart index required'})
                        callbacks=tuple(owner._callbacks.get(event,[]))
                        if callbacks:
                            if owner._event_queue.full():
                                error='VI_EVENT_QUEUE: callback queue full; event was not accepted'
                                owner._record_callback_error(error)
                                return self.reply(429,{'error':error})
                            owner._event_queue.put_nowait((callbacks,data))
                    else:return self.reply(404,{})
                    owner._cv.notify_all()
                return self.reply(200,{'ok':True})
        self._server=ThreadingHTTPServer((host,port),Handler);self._server.daemon_threads=True
        self.url=f'http://127.0.0.1:{self._server.server_port}/{self._token}/'
        self._thread=Thread(target=self._server.serve_forever,daemon=True);self._thread.start()
    def _valid_index(self,index):
        return type(index) is int and 0<=index<self._chart_count
    def _retain_ack(self,sequence,ok):
        layout=self._layout_updates.pop(sequence,None)
        if layout is not None:
            if ok:self.chart=layout[1];self._layout=_layout_signature(layout[1])
            self._layout_unknown=not ok
        pending=self._template_pending.pop(sequence,None)
        if not pending:return
        updates,expected=pending
        for index,chart in updates.items():
            if sequence<=self._template_versions.get(index,0):continue
            # Presentation was built against this retained context. A concurrent
            # data replacement makes that recipe uncertain, never silently old.
            if expected is not None:
                # A newer presentation ACK cannot certify the old recipe while
                # an earlier write to this output is still unacknowledged.
                unresolved=any(seq<sequence and index in pending[0]
                               for seq,pending in self._template_pending.items())
                if unresolved or self._templates.get(index) is not expected.get(index):chart=None
            if not ok:chart=None
            self._templates[index]=chart
            self._template_versions[index]=sequence
    def _record_callback_error(self,error):
        with self._cv:
            self.callback_errors.append(str(error))
            del self.callback_errors[:-100]
    def _event(self,callback,data,*,isolate=False):
        try:callback(deepcopy(data) if isolate else data)
        except Exception as e:self._record_callback_error(e)
    def _event_worker(self):
        while not self._closed:
            try:callbacks,data=self._event_queue.get(timeout=.1)
            except Empty:continue
            for index,callback in enumerate(callbacks):
                with self._cv:
                    if self._closed:return
                # Earlier handlers receive snapshots; the last owns the original.
                # One-handler events keep their existing zero-copy path.
                self._event(callback,data,isolate=index<len(callbacks)-1)
            # Do not retain a completed consumer closure/payload while idle.
            callback=callbacks=data=None
    def on(self,event: str,callback: Callable) -> 'LiveSession':
        if event not in ('click','viSelection'):raise VIError('VI_EVENT: Python forwarding currently supports click and viSelection; use vi.JS for other events')
        with self._cv:
            if self._closed:raise RuntimeError('VI_CLOSED: session closed')
            self._callbacks.setdefault(event,[]).append(callback)
            if not self._event_threads:
                self._event_threads=[Thread(target=self._event_worker,daemon=True) for _ in range(2)]
                for worker in self._event_threads:worker.start()
        return self
    def off(self,event: str,callback: Callable | None=None) -> 'LiveSession':
        """Detach matching handlers from future admissions, preserving accepted work."""
        if event not in ('click','viSelection'):raise VIError('VI_EVENT: Python forwarding currently supports click and viSelection; use vi.JS for other events')
        def same(handler):
            if handler is callback:return True
            if isinstance(handler,MethodType) and isinstance(callback,MethodType):
                return handler.__self__ is callback.__self__ and handler.__func__ is callback.__func__
            if isinstance(handler,BuiltinMethodType) and isinstance(callback,BuiltinMethodType):
                return handler.__self__ is callback.__self__ and handler.__name__==callback.__name__
            return False
        with self._cv:
            if self._closed:raise RuntimeError('VI_CLOSED: session closed')
            handlers=[] if callback is None else [h for h in self._callbacks.get(event,()) if not same(h)]
            if handlers:self._callbacks[event]=handlers
            else:self._callbacks.pop(event,None)
        return self
    def wait_ready(self,timeout: float=10,index: int=0) -> dict:
        if not self._valid_index(index):raise VIError('VI_INDEX: mounted integer chart index required')
        end=time.monotonic()+timeout
        with self._cv:
            while index not in self._ready:
                if self._closed:raise RuntimeError('VI_CLOSED: session closed')
                remaining=end-time.monotonic()
                if remaining<=0:raise TimeoutError('VI_TIMEOUT: no mounted browser instance acknowledged')
                self._cv.wait(remaining)
        current=self.state(index=index,timeout=max(.001,end-time.monotonic()))
        if current.get('status') not in ('mounted','applied') or current.get('recovery_required') or not current.get('chart_id'):raise VIError('VI_NOT_READY: browser did not acknowledge a healthy current instance')
        return current
    def _send(self,op: str,*,index: int=0,timeout: float=10,_retain=None,_expected=None,_context=None,_layout_update=None,**values) -> dict:
        if not self._valid_index(index):raise VIError('VI_INDEX: mounted integer chart index required')
        end=time.monotonic()+max(0,timeout)
        # Serialize admissions, not ACKs/events/closure. The lifecycle condition
        # must remain available while large native payloads are encoded.
        if not self._admission.acquire(timeout=max(0,end-time.monotonic())):
            with self._cv:
                if self._closed:raise RuntimeError('VI_CLOSED: session closed')
                if _context is not None:self._navigation_guard(_context)
            raise TimeoutError('VI_ADMISSION_TIMEOUT: command not queued; retry when admission is available or use a longer timeout')
        try:
            with self._cv:
                if self._closed:raise RuntimeError('VI_CLOSED: session closed')
                if _context is not None:self._navigation_guard(_context)
                if _retain is not None and len(self._template_pending)>=256:
                    raise RuntimeError('VI_QUEUE: unacknowledged template limit reached')
                if len(self._inflight | self._waiters.keys())>=256:raise RuntimeError('VI_QUEUE: unacknowledged command limit reached')
                seq=self._sequence+1
            command=dict(op=op,index=index,sequence=seq,**values)
            command['evals']=eval_paths(command)
            wire=dumps([command],host_trust=True)
            with self._cv:
                # close() may finish during encoding. No other admission can
                # overtake us; ACKs can only release existing capacity.
                if self._closed:raise RuntimeError('VI_CLOSED: session closed')
                if _context is not None:self._navigation_guard(_context)
                if _layout_update is not None:
                    if self._inflight:raise VIError('VI_LAYOUT_PENDING: complete earlier operations before relayout')
                    if self.chart is not _layout_update[0]:raise VIError('VI_LAYOUT_CONTEXT: layout changed during admission; retry')
                # Encoding cannot be interrupted. Refuse an expired positive
                # budget before assigning identity or committing any ownership.
                # timeout=0 still permits immediate admission without ACK wait.
                if timeout>0 and time.monotonic()>=end:
                    raise TimeoutError('VI_ADMISSION_TIMEOUT: command not queued; retry with a longer timeout for encoding and acknowledgement')
                self._sequence=seq
                if _layout_update is not None:self._layout_updates[seq]=_layout_update
                if _retain is not None:self._template_pending[seq]=(_retain,_expected)
                completion=[];self._waiters[seq]=completion
                self._inflight.add(seq)
                try:self._commands.put_nowait(wire)
                except Exception as e:
                    self._template_pending.pop(seq,None);self._layout_updates.pop(seq,None)
                    self._inflight.discard(seq);self._waiters.pop(seq,None)
                    raise RuntimeError('VI_QUEUE: pending command limit reached') from e
                self._cv.notify_all()
        finally:self._admission.release()
        with self._cv:
            try:
                # The bounded public history can roll over while this caller is
                # descheduled. Keep its first ACK until this call consumes it.
                while not completion:
                    if self._closed:raise RuntimeError('VI_CLOSED: session closed')
                    remaining=end-time.monotonic()
                    if remaining<=0:
                        self._expired[seq]=time.monotonic()
                        # Only timed-out, uncompleted commands own markers;
                        # the shared outstanding capacity bounds them to 256.
                        raise TimeoutError(f'VI_TIMEOUT: request {seq} unacknowledged; browser may apply it later')
                    self._cv.wait(remaining)
                ack=completion[0]
                if not ack['ok']:raise VIError('VI_BROWSER: '+str(ack.get('error') or ack.get('state',{}).get('error')))
                return deepcopy(ack['state'])
            finally:self._waiters.pop(seq,None)
    def receipt(self,sequence: int) -> dict | None:
        with self._cv:return deepcopy(self._acks.get(sequence))
    def _view_index(self,view,index):
        if view is not _UNSET:
            if type(index) is not int or index!=0:raise VIError('VI_VIEW: use a mounted view path or an explicit index, not both')
            from .experience import Composition
            node=self.chart;offset=0;remaining=view
            while True:
                if not isinstance(node,Composition):raise VIError('VI_VIEW: a mounted display is required for view selection')
                at,tail=node._view_child(remaining)
                offset+=sum(len(_flatten_charts(c)) for c in node.charts[:at])
                node=node.charts[at]
                if tail:remaining=tail;continue
                if isinstance(node,Composition):raise VIError('VI_VIEW: select one chart inside the mounted display')
                index=offset;break
        if not self._valid_index(index):raise VIError('VI_INDEX: mounted integer chart index required')
        return index
    def _relayout(self, *, view: Any=_UNSET, timeout: float=10, **placement) -> dict:
        """Change one mounted board's placement without replacing any chart.

        view is a stable nested path to a board. Leaves, panel order, aspect
        scientific state remain unchanged; aspect edits move existing DOM hosts. Receipts distinguish
        genuine native finished from unchanged geometry and hidden views.
        """
        from .experience import Composition
        from ._layout import board_css,height_hint
        if 'ids' in placement:raise VIError('VI_LAYOUT: mounted panel identities cannot change')
        with self._cv:
            if self._inflight:raise VIError('VI_LAYOUT_PENDING: complete admitted operations first')
            source=self.chart
        path=[] if view is _UNSET else list(view) if isinstance(view,(list,tuple)) else [view]
        node=source;indices=[]
        for part in path:
            if not isinstance(node,Composition):raise VIError('VI_LAYOUT: view must select a board')
            index,tail=node._view_child(part);indices.append(index);node=node.charts[index]
        if not isinstance(node,Composition) or node.kind!='board':raise VIError('VI_LAYOUT: select a mounted board')
        edited=node._relayout(**placement)
        def replace(parent,remaining):
            if not remaining:return edited
            index=remaining[0];children=list(parent.charts);children[index]=replace(children[index],remaining[1:])
            return Composition(children,kind=parent.kind,columns=parent.columns,titles=parent.titles,width=parent.width,
                               height=parent.height,label=parent.label,partitioned=parent.partitioned,**parent._placement_args)
        updated=replace(source,indices)
        # Match the existing renderer's composition preorder identity.
        group=0;target=None
        def walk(parent,current=()):
            nonlocal group,target
            if not isinstance(parent,Composition):return
            number=group;group+=1
            if current==tuple(indices):target=number
            for i,child in enumerate(parent.charts):walk(child,current+(i,))
        walk(source)
        key='vi-layout-'+str(target);container='viContainer'+str(target)
        heights=[edited.height if type(edited.height) in (int,float) else height_hint(x) for x in edited.charts]
        css=board_css('#'+key,container,edited._placement_args,edited.columns,heights)
        payload=dict(id=key,panels=edited.ids,css=css,timeout_ms=max(1,int(timeout*900)))
        if 'aspects' in placement:payload['aspects']=edited._placement_args['aspects']
        return self._send('layout',timeout=timeout,_layout_update=(source,updated),placement=payload)

    def _replace_chart(self,chart: Chart,*,index: int=0,view: Any=_UNSET,timeout: float=10) -> dict:
        """Update one chart, or all leaves of the same mounted display layout.

        view selects one nested leaf from a same-layout retained display (or
        targets one supplied Chart). Capture a paused current recipe explicitly
        before structural edits when its observed scientific position is wanted.

        Displays delegate to update_many: receipts remain per output and are
        not transactional. Use relayout() for placement-only changes on existing boards.
        """
        target=self._view_index(view,index)
        from .experience import Composition
        if isinstance(chart,Composition):
            if (view is _UNSET and index!=0) or _layout_signature(chart)!=self._layout:
                raise VIError('VI_DISPLAY_LAYOUT: update the same mounted layout at index 0; use a new session for layout or panel-title changes')
            if view is _UNSET:return self._replace_many(dict(enumerate(_flatten_charts(chart))),timeout=timeout)
            chart=_flatten_charts(chart)[target]
        return self._send('chart',index=target,timeout=timeout,chart=chart_payload(chart),_retain={target:chart})
    def snapshot(self, *, capture_position: bool = False, timeout: float = 10) -> Chart:
        """Return retained recipes; optionally capture a proved paused position.

        The default remains a local model-acknowledged snapshot without browser
        I/O. Opt-in position capture uses two stable readbacks, requires genuine
        paint, paused/in-sync supplied frames and known matching metadata. It
        stores existing frames.index and selected identity keys in the archive
        UI envelope. Native browser option edits and playing state are not captured. Multi-output readbacks are observed
        sequentially, not atomic or transactional.
        """
        if type(capture_position) is not bool:raise VIError('VI_SNAPSHOT: capture_position requires a boolean')
        with self._cv:
            if self._closed:raise RuntimeError('VI_CLOSED: session closed')
            if self._layout_unknown:raise VIError('VI_LAYOUT_CONTEXT: relayout was not verified; retry relayout or reopen the session')
            if self._inflight:raise VIError('VI_SNAPSHOT_PENDING: wait for admitted operations to complete')
            leaves=[self._templates.get(i) for i in range(self._chart_count)]
            versions=dict(self._template_versions)
            if any(c is None for c in leaves):raise VIError('VI_SNAPSHOT_CONTEXT: retained context unknown; supply a known update')
        if not capture_position:return _retained_display(self.chart,leaves)
        import math
        if type(timeout) not in (int,float) or not math.isfinite(timeout) or timeout<0:
            raise VIError('VI_SNAPSHOT: timeout requires a finite nonnegative number')
        end=time.monotonic()+timeout
        def read(index):
            remaining=end-time.monotonic()
            if remaining<=0:raise TimeoutError('VI_TIMEOUT: paused snapshot readback deadline expired')
            return self.state(index=index,timeout=remaining)
        first=[read(i) for i in range(self._chart_count)];captured=[]
        for chart,state in zip(leaves,first):
            if state.get('stage')!='render_finished' or state.get('error') or state.get('recovery_required') or state.get('status')!='applied':
                raise VIError('VI_SNAPSHOT_UNSETTLED: require a genuinely painted current chart')
            if chart._frames:
                playback=state.get('playback') or {}
                if playback.get('playing') is not False:raise VIError('VI_SNAPSHOT_PLAYING: pause the supplied timeline before capture')
                if playback.get('in_sync') is not True or playback.get('error'):
                    raise VIError('VI_SNAPSHOT_UNSETTLED: supplied timeline is not in sync')
                position=playback.get('index')
                if type(position) is not int or not 1<=position<=len(chart._frames['frames']):
                    raise VIError('VI_SNAPSHOT_CONTEXT: unknown supplied frame position')
                expected=chart._frames['frames'][position-1]['metadata'].get('frame')
                actual=(state.get('metadata') or {}).get('frame')
                if state.get('metadata_status')!='current' or actual!=expected or playback.get('key')!=chart._frames['keys'][position-1]:
                    raise VIError('VI_SNAPSHOT_CONTEXT: browser frame does not match the retained supplied recipe')
                captured.append(chart._evolve(index=position,autoplay=False))
            else:captured.append(copy(chart))
        for chart,state in zip(captured,first):
            selection=state.get('selection')
            if state.get('selection_error') or not isinstance(selection,dict) or not isinstance(selection.get('keys'),list) or any(not isinstance(k,str) for k in selection['keys']):
                raise VIError('VI_SNAPSHOT_SELECTION: selected identities are not available as supported keys')
            chart._selection_keys=tuple(selection['keys'])
        second=[read(i) for i in range(self._chart_count)]
        fields=('chart_id','revision','status','stage','metadata_status','metadata','playback','selection','selection_error','error','recovery_required')
        if any(any(a.get(k)!=b.get(k) for k in fields) for a,b in zip(first,second)):
            raise VIError('VI_SNAPSHOT_CHANGED: browser state changed during capture; pause and retry')
        with self._cv:
            if self._inflight or self._template_versions!=versions or any(self._templates.get(i) is not c for i,c in enumerate(leaves)):
                raise VIError('VI_SNAPSHOT_CHANGED: retained recipe changed during capture; retry after completion')
        return _retained_display(self.chart,captured)
    def _replace_many(self,charts: dict[int,Chart],*,timeout: float=10) -> dict:
        charts=dict(charts)
        if not charts or not all(self._valid_index(i) for i in charts):raise VIError('VI_INDEX: nonempty mapping of mounted integer chart indices required')
        return self._send('many',timeout=timeout,charts=[dict(index=i,chart=chart_payload(c)) for i,c in charts.items()],_retain=charts)
    def _customize(self,*,index: int=0,view: Any=_UNSET,timeout: float=10,title: Any=_UNSET,font_size: Any=_UNSET,
                  font_family: Any=_UNSET,palette: Any=_UNSET,background: Any=_UNSET,foreground: Any=_UNSET,**settings) -> dict:
        """Apply Chart.customize settings without retransmitting mapped data.

        A mounted display can select one leaf by view title/index or an explicit
        nested tuple/list path, using Composition.edit_view selector semantics.
        Presentation edits preserve current playback and leave other views alone.
        Frames use the existing presentation-overlay protocol. Unknown native
        data changes require update(), and arbitrary ECharts patches use patch().
        """
        index=self._view_index(view,index)
        with self._cv:template=self._templates.get(index)
        if template is None:raise VIError('VI_LIVE_STYLE: retained context unavailable; use update() or native patch()')
        for k,v in dict(title=title,font_size=font_size,font_family=font_family,palette=palette,background=background,foreground=foreground).items():
            if v is not _UNSET:settings[k]=v
        if settings.get('native') and any(k in settings['native'] for k in ('dataset','series')):raise VIError('VI_LIVE_STYLE: use update/patch for native data or series changes')
        edited=template._customize(**settings);receipt=None
        # Presentation changes do not change the live engine's init contract.
        # Standalone edited charts may choose a new theme on their next mount.
        for field in ('theme','renderer','registerTheme','init'):
            if field in template._controls:edited._controls[field]=template._controls[field]
            else:edited._controls.pop(field,None)
        expected=template
        if template._frames:
            if edited._frame_ops:receipt=self._send('frame_style',index=index,timeout=timeout,ops=edited._frame_ops,_retain={index:edited},_expected={index:expected})
        else:
            patch=presentation_patch(template._option,edited._option)
            if patch:
                # An explicit high-level retirement removes component models;
                # ordinary native patch merge semantics remain caller-owned.
                settings={'settings':{'replaceMerge':['dataZoom']}} if isinstance(patch.get('dataZoom'),list) and not patch['dataZoom'] else {}
                receipt=self._send('style',index=index,timeout=timeout,option=patch,metadata=edited._metadata,
                                   _retain={index:edited},_expected={index:expected},**settings)
        if receipt is not None:expected=edited
        if edited._controls.get('on')!=template._controls.get('on'):
            receipt=self._send('events',index=index,timeout=timeout,on=edited._controls.get('on',[]),_retain={index:edited},_expected={index:expected})
        return receipt if receipt is not None else self._send('state',index=index,timeout=timeout,_retain={index:edited},_expected={index:expected})
    def state(self,*,index: int=0,include_option: bool=False,timeout: float=10) -> dict:
        return self._send('state',index=index,timeout=timeout,include_option=include_option)
    def wait_painted(self,receipt: dict,*,index: int | None=None,timeout: float=10) -> dict:
        """Wait for the receipt's output(s), or one explicitly selected output.

        Batch targets share one deadline. Results are observations of each target,
        not an atomic snapshot. Legacy single receipts without an index use zero.
        Layout receipts retain native visibility facts: an affected hidden output
        refuses a whole-display paint claim. Activate it and relayout again, or
        select a currently visible output explicitly with index.
        """
        batch=receipt.get('outputs')
        if batch is not None:
            targets=[(o['index'],o['state']) for o in batch]
            if index is not None:targets=[t for t in targets if t[0]==index]
            if receipt.get('layout_id') and any(o.get('layout',{}).get('paint')=='deferred-hidden' for o in batch if index is None or o['index']==index):
                raise VIError('VI_LAYOUT_PAINT_PENDING: activate hidden affected views and relayout again; hidden geometry is not acknowledged paint')
        else:targets=[(receipt.get('index',0) if index is None else index,receipt)]
        if not targets or any(not self._valid_index(i) for i,_ in targets) or (index is not None and not self._valid_index(index)):
            raise VIError('VI_INDEX: paint receipt target unavailable')
        end=time.monotonic()+timeout
        painted={}
        while True:
            for target,expected in targets:
                if target in painted:continue
                remaining=end-time.monotonic()
                if remaining<=0:raise TimeoutError('VI_TIMEOUT: supplied target paint not acknowledged')
                state=self.state(index=target,timeout=remaining)
                if state['chart_id']!=expected['chart_id'] or state['revision']!=expected['revision']:
                    raise VIError('VI_SUPERSEDED: target revision no longer current')
                if state.get('recovery_required') or state.get('status') in ('failed','refused','disposed','unmounted'):
                    raise VIError('VI_BROWSER: '+str(state.get('error') or 'paint unavailable: '+str(state.get('status'))))
                if state.get('stage')=='render_finished':painted[target]=state
            if len(painted)==len(targets):
                if batch is None or index is not None:return painted[targets[0][0]]
                outputs=[dict(index=i,state=painted[i]) for i,_ in targets]
                return dict(outputs[0]['state'],outputs=outputs)
            remaining=end-time.monotonic()
            if remaining<=0:raise TimeoutError('VI_TIMEOUT: supplied target paint not acknowledged')
            time.sleep(min(.01,remaining))
    def _patch_native(self,option: dict,*,index: int=0,settings: dict | None=None,timeout: float=10) -> dict:
        settings=settings or {}
        replaced=settings.get('replaceMerge')
        if not isinstance(replaced,(str,list,tuple)):replaced=()
        if isinstance(replaced,str):replaced=[replaced]
        # Native replacement can remove data even when the patch omits it.
        # Track it through the same ACK/causality rules as explicit data patches.
        not_merge=settings.get('notMerge')
        # JSON arrays/objects are truthy in JavaScript, including empty ones.
        reset=bool(not_merge) or isinstance(not_merge,(list,tuple,dict))
        data_change=reset or any(k in option or k in replaced for k in ('series','dataset'))
        return self._send('patch',index=index,option=option,settings=settings,timeout=timeout,_retain={index:None} if data_change else None)
    def append_data(self,params: dict,*,index: int=0,timeout: float=10) -> dict:
        return self._send('append',index=index,params=params,timeout=timeout,_retain={index:None})
    def dispatch_action(self,action: dict,*,index: int=0,timeout: float=10) -> dict:
        return self._send('action',index=index,action=action,timeout=timeout)
    def _navigation_guard(self,context):
        index,chart,versions=context
        if self._inflight or self._templates.get(index) is not chart or self._template_versions!=versions:
            raise VIError('VI_NAV_CHANGED: retained context changed or another command is pending; command not queued')
    def _navigation_context(self,index):
        if not self._valid_index(index):raise VIError('VI_INDEX: mounted integer chart index required')
        with self._cv:
            if self._closed:raise RuntimeError('VI_CLOSED: session closed')
            chart=self._templates.get(index)
            if chart is None or not chart._frames or not chart._frames.get('navigation'):
                raise VIError('VI_NAV_CONTEXT: known supplied-frame context required')
            context=(index,chart,dict(self._template_versions));self._navigation_guard(context)
            return context
    @staticmethod
    def _navigation_remaining(end):
        remaining=end-time.monotonic()
        if remaining<=0:raise TimeoutError('VI_TIMEOUT: navigation deadline expired before the next command')
        return remaining
    @staticmethod
    def _navigation_deadline(timeout):
        import math
        if type(timeout) not in (int,float) or not math.isfinite(timeout) or timeout<0:
            raise VIError('VI_NAV_TIMEOUT: finite nonnegative timeout required')
        return time.monotonic()+timeout
    @staticmethod
    def _navigation_position(chart,state):
        p=state.get('playback') or {};position=p.get('index');frames=chart._frames
        if state.get('status')!='applied' or state.get('error') or state.get('recovery_required') or p.get('playing') is not False or p.get('in_sync') is not True or p.get('error'):
            raise VIError('VI_NAV_STATE: require a paused, in-sync acknowledged supplied frame')
        if type(position) is not int or not 1<=position<=len(frames['frames']):
            raise VIError('VI_NAV_STATE: unknown supplied position')
        if state.get('metadata_status')!='current' or p.get('key')!=frames['keys'][position-1] or (state.get('metadata') or {}).get('frame')!=frames['frames'][position-1]['metadata'].get('frame'):
            raise VIError('VI_NAV_STATE: browser key/metadata do not match the retained supplied frame')
        return position
    def seek(self,frame: int | None=None,*,time: Any=_UNSET,scenario: Any=_UNSET,index: int=0,timeout: float=10) -> dict:
        """Seek a one-based frame or exact supplied time/scenario coordinates.

        Partial coordinates retain roles from a paused acknowledged browser
        frame. No nearest-time interpolation or scientific state is calculated.
        Returns the existing model receipt; use wait_painted for genuine paint.
        """
        if not self._valid_index(index):raise VIError('VI_INDEX: mounted integer chart index required')
        if frame is not None:
            if time is not _UNSET or scenario is not _UNSET or type(frame) is not int or frame<1:
                raise VIError('VI_SEEK: choose a positive one-based frame or supplied time/scenario')
            return self._send('seek',index=index,frame=frame,timeout=timeout)
        if time is _UNSET and scenario is _UNSET:raise VIError('VI_SEEK: supply frame, time or scenario')
        end=self._navigation_deadline(timeout);context=self._navigation_context(index);chart=context[1];nav=chart._frames['navigation']
        roles=list(nav['scenario_names'])+[nav['time_name']];values={}
        if time is not _UNSET:values[nav['time_name']]=time
        if scenario is not _UNSET:
            if isinstance(scenario,dict):values.update(scenario)
            elif len(nav['scenario_names'])==1:values[nav['scenario_names'][0]]=scenario
            else:raise VIError('VI_SEEK: name supplied scenario roles')
            if not nav['scenario_names'] or any(n not in nav['scenario_names'] for n in (scenario if isinstance(scenario,dict) else nav['scenario_names'])):
                raise VIError('VI_SEEK: unknown supplied scenario role')
        from ._data import transport
        import polars as pl
        encoded={}
        for name,value in values.items():
            try:
                column=value.rename(name) if isinstance(value,pl.Series) else pl.Series(name,[value])
                if len(column)!=1:raise VIError('VI_SEEK: one supplied value per coordinate required')
                data,types=transport(pl.DataFrame(column),[name]);encoded[name]=(data[name][0],types[name])
            except (TypeError,ValueError) as error:raise VIError('VI_SEEK: unsupported supplied coordinate: '+str(error)) from error
        if len(values)<len(roles):
            state=self.state(index=index,timeout=self._navigation_remaining(end));position=self._navigation_position(chart,state)
            prior=chart._frames['frames'][position-1]['metadata']['frame']
            for name in roles:
                if name not in encoded:encoded[name]=(prior['key'][name],prior['key_types'][name])
        def compatible(value,kind,actual,actual_kind):
            if value is None:return actual is None
            # Category widths are representation details; dates/time zones are not.
            family=lambda k:'integer' if k.startswith(('Int','UInt')) else 'float' if k.startswith('Float') else 'String' if k.startswith(('Categorical','Enum')) else k
            return family(kind)==family(actual_kind) and dumps(value)==dumps(actual)
        matches=[]
        for at,f in enumerate(chart._frames['frames'],1):
            key=f['metadata']['frame']
            if all(compatible(v,k,key['key'][n],key['key_types'][n]) for n,(v,k) in encoded.items()):matches.append(at)
        if len(matches)!=1:raise VIError('VI_SEEK: coordinates must identify exactly one supplied frame')
        return self._send('seek',index=index,frame=matches[0],timeout=self._navigation_remaining(end),_context=context)
    def step(self,delta: int=1,*,index: int=0,timeout: float=10) -> dict:
        """Pause, then move within the current supplied scenario; never wrap."""
        if type(delta) is not int or delta==0:raise VIError('VI_STEP: nonzero integer delta required')
        return self._navigate_relative(delta,index,timeout)
    def rewind(self,*,index: int=0,timeout: float=10) -> dict:
        """Pause and return to the first supplied frame of the current scenario."""
        return self._navigate_relative(None,index,timeout)
    def _navigate_relative(self,delta,index,timeout):
        end=self._navigation_deadline(timeout);context=self._navigation_context(index);chart=context[1]
        state=self.pause(index=index,timeout=self._navigation_remaining(end));position=self._navigation_position(chart,state)
        nav=chart._frames['navigation'];group=nav['scenario_keys'][position-1];sequence=nav['positions'][nav['scenarios'].index(group)]
        at=0 if delta is None else sequence.index(position)+delta
        if not 0<=at<len(sequence):raise VIError('VI_STEP_BOUNDARY: no supplied frame in that direction; paused current frame preserved')
        return self._send('seek',index=index,frame=sequence[at],timeout=self._navigation_remaining(end),_context=context)
    def play(self,*,index: int=0,interval: float | None=None,loop: bool | None=None,timeout: float=10) -> dict:
        """Play supplied states; omitted cadence/loop retain registered settings."""
        import math
        settings={}
        if interval is not None:
            if type(interval) not in (int,float) or not math.isfinite(interval) or interval<16:
                raise VIError('VI_PLAY: interval requires at least16 finite milliseconds')
            settings['interval']=interval
        if loop is not None:
            if type(loop) is not bool:raise VIError('VI_PLAY: loop requires a boolean')
            settings['loop']=loop
        return self._send('play',index=index,settings=settings,timeout=timeout)
    def pause(self,*,index: int=0,timeout: float=10) -> dict:return self._send('pause',index=index,timeout=timeout)
    def select(self,keys: list[str],*,index: int=0,replace: bool=True,timeout: float=10) -> dict:
        return self._send('select',index=index,keys=keys,settings=dict(replace=replace),timeout=timeout)
    def iframe(self,*,height: int=600) -> str:
        from html import escape
        return '<iframe title="Live PlotEngine session" src="'+escape(self.url,quote=True)+'" style="width:100%;height:'+str(int(height))+'px;border:0"></iframe>'
    def _repr_html_(self) -> str:return self.iframe()
    def show(self):
        import webbrowser
        webbrowser.open(self.url)
    def close(self):
        if self._closed:return
        with self._cv:
            self._closed=True;self._cv.notify_all()
            while True:
                try:self._event_queue.get_nowait()
                except Empty:break
        while True:
            try:self._commands.get_nowait()
            except Empty:break
        try:self._commands.put_nowait(None)
        except Exception:pass
        self._server.shutdown();self._server.server_close();self._thread.join(timeout=2)
        self._acks.clear();self._waiters.clear();self._inflight.clear();self._ready.clear();self._expired.clear();self._callbacks.clear();self._templates.clear();self._template_pending.clear();self._template_versions.clear();self.chart=None
    def __enter__(self):return self
    def __exit__(self,*args):self.close()
