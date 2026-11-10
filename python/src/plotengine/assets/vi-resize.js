/* Container drag handles. The chart instance and the Display grid stay in place. */
(function(root){'use strict';
 var MIN_HOST_W=160, MIN_HOST_H=120, MIN_TRACK=100, PRESENT_H=460, PHONE=560;
 function px(value){var m=/^\s*(\d+(?:\.\d+)?)px\s*$/.exec(value||'');return m?parseFloat(m[1]):null;}
 function tracks(value){
  if(!value||value==='none')return [];
  return value.split(/\s+/).map(parseFloat).filter(function(n){return isFinite(n)&&n>0;});
 }
 function shares(sizes){
  var total=sizes.reduce(function(a,b){return a+b;},0)||1;
  return sizes.map(function(v){return Math.round(v/total*sizes.length*1000)/1000;});
 }
 function disabled(node){return !!(node&&node.closest&&node.closest('[data-vi-resize="off"]'));}
 function frameRequested(el){return !!(el&&el.closest&&el.closest('[data-vi-resize="frame"]'));}
 function hostOwned(el){
  if(document.documentElement.getAttribute('data-vi-sizing')==='host')return true;
  if(el.closest&&el.closest('[data-vi-sizing="host"]'))return true;
  if(root.HTMLWidgets&&root.HTMLWidgets.shinyMode)return true;
  if(el.closest&&el.closest('.shiny-bound-output'))return true;
  try{if(root.top!==root.self)return true;}catch(e){return true;}
  return false;
 }
 function displayOwned(el){
  return !!(el.closest&&el.closest('.vi-layout, .vi-layout-grid, [data-vi-panel], [data-vi-tabs], .vi-tabs, .vi-section, .vi-resize-section'));
 }
 function fill(el){
  el.style.setProperty('width','100%','important');
  el.style.setProperty('height','100%','important');
  el.style.boxSizing='border-box';
 }
 function styleOnce(){
  if(document.getElementById('vi-resize-style'))return;
  var tag=document.createElement('style');tag.id='vi-resize-style';
  tag.textContent=[
    '.vi-resize-host{position:relative;box-sizing:border-box;border:1px solid rgba(36,88,166,.35);border-radius:12px;background:transparent}',
    '.vi-resize-handle{position:absolute;z-index:6;touch-action:none;background:transparent}',
    '.vi-resize-e{top:0;right:-4px;width:10px;height:100%;cursor:ew-resize}',
    '.vi-resize-s{left:0;bottom:-4px;height:10px;width:100%;cursor:ns-resize}',
    '.vi-resize-se{right:-4px;bottom:-4px;width:16px;height:16px;cursor:nwse-resize}',
    '.vi-resize-se::after{content:"";position:absolute;right:3px;bottom:3px;width:8px;height:8px;border-right:2px solid #2458a6;border-bottom:2px solid #2458a6}',
    '.vi-resize-col,.vi-resize-row{position:absolute;z-index:6;touch-action:none}',
    '.vi-resize-col{cursor:ew-resize;z-index:7}.vi-resize-row{cursor:ns-resize;z-index:6}',
    '.vi-resize-col::after,.vi-resize-row::after{content:"";position:absolute;background:#2458a6;border-radius:99px;opacity:.9}',
    '.vi-resize-col::after{width:4px;height:28px;left:50%;top:18%;transform:translate(-50%,-50%)}',
    '.vi-resize-row::after{height:4px;width:28px;left:18%;top:50%;transform:translate(-50%,-50%)}',
    '.vi-resize-section{position:relative;box-sizing:border-box;min-height:120px}',
    '.vi-resize-section>.plotengine,.vi-resize-section>.html-widget{width:100%!important;height:100%!important}'
  ].join('');
  document.head.appendChild(tag);
 }
 function drag(handle, hooks){
  handle.addEventListener('pointerdown',function(ev){
    if(ev.button!=null&&ev.button!==0)return;
    ev.preventDefault();ev.stopPropagation();
    var origin={x:ev.clientX,y:ev.clientY};
    if(hooks.down)hooks.down(ev,origin);
    function move(e){if(e.pointerId!==ev.pointerId)return;e.preventDefault();hooks.move(e,origin);}
    function up(e){if(e.pointerId!==ev.pointerId)return;handle.removeEventListener('pointermove',move);handle.removeEventListener('pointerup',up);handle.removeEventListener('pointercancel',up);if(hooks.up)hooks.up(e);}
    try{handle.setPointerCapture(ev.pointerId);}catch(ignore){}
    handle.addEventListener('pointermove',move);
    handle.addEventListener('pointerup',up);
    handle.addEventListener('pointercancel',up);
  });
  handle.addEventListener('keydown',function(ev){
    var step=ev.shiftKey?32:16;
    var dx=ev.key==='ArrowRight'?step:ev.key==='ArrowLeft'?-step:0;
    var dy=ev.key==='ArrowDown'?step:ev.key==='ArrowUp'?-step:0;
    if(!dx&&!dy)return;
    ev.preventDefault();ev.stopPropagation();
    var origin={x:0,y:0};
    if(hooks.down)hooks.down(ev,origin);
    hooks.move({clientX:dx,clientY:dy,pointerId:null,preventDefault:function(){}},origin);
    if(hooks.up)hooks.up(ev);
  });
 }
 function ensureHandles(host){
  if(host.querySelector(':scope > .vi-resize-handle'))return;
  ['e','s','se'].forEach(function(dir){
    var handle=document.createElement('div');
    handle.className='vi-resize-handle vi-resize-'+dir;
    handle.tabIndex=0;
    handle.setAttribute('role','separator');
    handle.setAttribute('aria-orientation',dir==='s'?'horizontal':'vertical');
    handle.setAttribute('aria-label',dir==='e'?'Resize width':dir==='s'?'Resize height':'Resize width and height');
    host.appendChild(handle);
    drag(handle,{
      down:function(){handle.__box={w:host.offsetWidth,h:host.offsetHeight};},
      move:function(ev,origin){
        var dw=ev.clientX-origin.x, dh=ev.clientY-origin.y;
        if(dir!=='s')host.style.width=Math.max(MIN_HOST_W,Math.round(handle.__box.w+dw))+'px';
        if(dir!=='e')host.style.height=Math.max(MIN_HOST_H,Math.round(handle.__box.h+dh))+'px';
      }
    });
  });
 }
 function wrapStandalone(el){
  var host=el.closest&&el.closest('.vi-resize-host');
  if(!host){
    host=document.createElement('div');
    host.className='vi-resize-host';
    host.setAttribute('data-vi-resize','standalone');
    var sw=el.style.width, sh=el.style.height;
    var w=px(sw), h=px(sh);
    host.style.width=w!=null?w+'px':(sw&&sw!=='auto'?sw:'100%');
    host.style.height=h!=null?h+'px':PRESENT_H+'px';
    host.style.minWidth=MIN_HOST_W+'px';
    host.style.minHeight=MIN_HOST_H+'px';
    if(el.parentNode)el.parentNode.insertBefore(host,el);
    host.appendChild(el);
  }
  fill(el);
  ensureHandles(host);
 }
 function panels(board){return [...board.children].filter(function(el){return el.nodeType===1&&el.hasAttribute('data-vi-panel');});}
 function rowSpan(panel, rowCount){
  var cs=getComputedStyle(panel), start=parseInt(cs.gridRowStart,10);
  if(!isFinite(start)||start<1)start=1;
  var end=cs.gridRowEnd||'', span=1, m=/span\s+(\d+)/.exec(end);
  if(m)span=parseInt(m[1],10);
  else if(/^\d+$/.test(end))span=parseInt(end,10)-start;
  if(!isFinite(span)||span<1)span=1;
  if(start-1+span>rowCount)span=Math.max(1,rowCount-start+1);
  return {start:start,span:span};
 }
 function applyRowMins(board, sizes){
  var gap=parseFloat(getComputedStyle(board).rowGap)||0;
  panels(board).forEach(function(panel){
    var at=rowSpan(panel, sizes.length), h=0, k;
    for(k=0;k<at.span;k++)h+=sizes[at.start-1+k]||0;
    h+=gap*Math.max(0,at.span-1);
    h=Math.max(MIN_TRACK,Math.round(h));
    panel.style.minHeight=h+'px';
    var header=panel.querySelector(':scope > .vi-partition-header');
    var body=panel.querySelector(':scope > .vi-partition-body');
    if(body)body.style.minHeight=Math.max(MIN_TRACK,h-(header?header.offsetHeight:0))+'px';
  });
 }
 function setRows(board, sizes){
  board.style.gridTemplateRows=sizes.map(function(v){return Math.round(v)+'px';}).join(' ');
  applyRowMins(board, sizes);
 }
 function layoutBoard(board){
  var cs=getComputedStyle(board);
  var cols=tracks(cs.gridTemplateColumns), rows=tracks(cs.gridTemplateRows);
  var colGap=parseFloat(cs.columnGap)||0, rowGap=parseFloat(cs.rowGap)||0;
  var padL=parseFloat(cs.paddingLeft)||0, padT=parseFloat(cs.paddingTop)||0;
  var phone=board.dataset.viPhone==='1';
  board.__viCols=board.__viCols||[];
  board.__viRows=board.__viRows||[];
  var nCol=phone?0:Math.max(0,cols.length-1);
  var nRow=Math.max(0,rows.length-1)+(rows.length?1:0);
  function grow(list, count, className, bind){
    while(list.length<count){
      var handle=document.createElement('div');
      handle.className='vi-resize-handle '+className;
      handle.tabIndex=0;
      handle.setAttribute('role','separator');
      board.appendChild(handle);
      bind(handle);
      list.push(handle);
    }
    list.forEach(function(handle,i){handle.hidden=i>=count;});
  }
  grow(board.__viCols, nCol, 'vi-resize-col', function(handle){
    handle.setAttribute('aria-orientation','vertical');
    handle.setAttribute('aria-label','Resize adjacent columns');
    drag(handle,{
      down:function(){handle.__sizes=tracks(getComputedStyle(board).gridTemplateColumns);},
      move:function(ev,origin){
        var i=+handle.dataset.index, sizes=handle.__sizes.slice(), sum=sizes[i]+sizes[i+1];
        var a=sizes[i]+(ev.clientX-origin.x);
        if(sum<MIN_TRACK*2)return;
        a=Math.max(MIN_TRACK,Math.min(sum-MIN_TRACK,a));
        sizes[i]=a;sizes[i+1]=sum-a;
        var text=shares(sizes).map(function(v){return v+'fr';}).join(' ');
        board.style.gridTemplateColumns=text;
        board.dataset.viUserColumns=text;
        layoutBoard(board);
      }
    });
  });
  grow(board.__viRows, nRow, 'vi-resize-row', function(handle){
    handle.setAttribute('aria-orientation','horizontal');
    handle.setAttribute('aria-label','Resize row');
    drag(handle,{
      down:function(){handle.__sizes=tracks(getComputedStyle(board).gridTemplateRows);},
      move:function(ev,origin){
        var sizes=handle.__sizes.slice(), i=+handle.dataset.index;
        if(!sizes.length)return;
        sizes[i]=Math.max(MIN_TRACK,sizes[i]+(ev.clientY-origin.y));
        setRows(board, sizes);
        layoutBoard(board);
      }
    });
  });
  var x=padL, i;
  for(i=0;i<nCol;i++){
    x+=cols[i];
    var col=board.__viCols[i];
    col.dataset.index=String(i);
    col.hidden=false;
    col.style.left=x+'px';
    col.style.top='0';
    col.style.width=Math.max(colGap,8)+'px';
    col.style.height='100%';
    x+=colGap;
  }
  var y=padT;
  for(i=0;i<rows.length;i++){
    var rowHandle=board.__viRows[i];
    var boundary=i<rows.length-1;
    y+=rows[i];
    rowHandle.dataset.index=String(i);
    rowHandle.hidden=false;
    rowHandle.style.left='0';
    rowHandle.style.top=(boundary?y:y-6)+'px';
    rowHandle.style.height=Math.max(boundary?rowGap:10,8)+'px';
    rowHandle.style.width='100%';
    if(boundary)y+=rowGap;
  }
 }
 function syncPhone(board, frame){
  var phone=frame.clientWidth<=PHONE;
  if(phone){
    if(board.dataset.viPhone!=='1'){
      board.dataset.viPhone='1';
      if(board.style.gridTemplateColumns)board.dataset.viUserColumns=board.style.gridTemplateColumns;
      board.style.gridTemplateColumns='';
    }
    (board.__viCols||[]).forEach(function(handle){handle.hidden=true;});
  }else if(board.dataset.viPhone==='1'){
    delete board.dataset.viPhone;
    if(board.dataset.viUserColumns)board.style.gridTemplateColumns=board.dataset.viUserColumns;
    layoutBoard(board);
  }
 }
 function installBoard(board){
  if(!board||board.getAttribute('data-vi-resize')==='off'||disabled(board))return;
  if(board.__viResizeBoard){layoutBoard(board);return;}
  board.__viResizeBoard=true;
  if(getComputedStyle(board).position==='static')board.style.position='relative';
  var frame=board.closest('.vi-layout-frame')||board;
  var watch=new ResizeObserver(function(){if(board.__viResizeBoard){syncPhone(board,frame);if(board.dataset.viPhone!=='1')layoutBoard(board);}});
  watch.observe(frame);
  layoutBoard(board);
  syncPhone(board, frame);
 }
 function installTabs(root){
  if(!root||root.__viTabsResize||disabled(root))return;
  root.__viTabsResize=true;
  if(getComputedStyle(root).position==='static')root.style.position='relative';
  function list(){return [...root.querySelectorAll(':scope > [role=tabpanel]')];}
  list().forEach(function(panel){
    if(px(panel.style.height)==null){
      var chart=panel.querySelector('.plotengine, .html-widget');
      var h=chart?(px(chart.style.height)||chart.offsetHeight||PRESENT_H):PRESENT_H;
      if(h<MIN_HOST_H)h=PRESENT_H;
      panel.style.height=Math.round(h)+'px';
    }
    panel.style.position='relative';
    var chart=panel.querySelector('.plotengine, .html-widget');
    if(chart)fill(chart);
  });
  var handle=document.createElement('div');
  handle.className='vi-resize-handle vi-resize-s';
  handle.tabIndex=0;
  handle.setAttribute('role','separator');
  handle.setAttribute('aria-orientation','horizontal');
  handle.setAttribute('aria-label','Resize tab panel');
  root.appendChild(handle);
  drag(handle,{
    down:function(){var panel=list()[0];handle.__h=panel?panel.getBoundingClientRect().height:PRESENT_H;},
    move:function(ev,origin){
      var h=Math.max(MIN_HOST_H,Math.round(handle.__h+(ev.clientY-origin.y)));
      list().forEach(function(panel){
        panel.style.height=h+'px';
        var chart=panel.querySelector('.plotengine, .html-widget');
        if(chart)fill(chart);
      });
    }
  });
 }
 function installSection(details){
  if(!details||details.__viSectionResize||disabled(details))return;
  if(details.querySelector('.vi-layout, .vi-layout-grid'))return;
  var chart=details.querySelector('.plotengine, .html-widget');
  if(!chart)return;
  details.__viSectionResize=true;
  var box=details.querySelector(':scope > .vi-resize-section');
  if(!box){
    box=document.createElement('div');
    box.className='vi-resize-section';
    var summary=details.querySelector(':scope > summary');
    [...details.childNodes].filter(function(node){return node!==summary;}).forEach(function(node){box.appendChild(node);});
    details.appendChild(box);
  }
  if(px(box.style.height)==null){
    var h=px(chart.style.height)||PRESENT_H;
    box.style.height=Math.max(MIN_HOST_H,Math.round(h))+'px';
  }
  fill(chart);
  if(box.querySelector(':scope > .vi-resize-handle'))return;
  var handle=document.createElement('div');
  handle.className='vi-resize-handle vi-resize-s';
  handle.tabIndex=0;
  handle.setAttribute('role','separator');
  handle.setAttribute('aria-label','Resize section');
  box.appendChild(handle);
  drag(handle,{
    down:function(){handle.__h=box.clientHeight;},
    move:function(ev,origin){box.style.height=Math.max(MIN_HOST_H,Math.round(handle.__h+(ev.clientY-origin.y)))+'px';}
  });
 }
 function prepare(el){
  if(!el||!el.classList)return;
  styleOnce();
  var board=el.closest&&el.closest('.vi-layout, .vi-layout-grid');
  if(board)installBoard(board);
  var tabs=el.closest&&el.closest('[data-vi-tabs], .vi-tabs');
  if(tabs)installTabs(tabs);
  var details=el.closest&&el.closest('details');
  if(details)installSection(details);
  if(disabled(el)||displayOwned(el)){if(!disabled(el))fill(el);return;}
  // An explicit frame stays available inside a host report, including an iframe.
  // data-vi-sizing="host" and data-vi-resize="off" still fill without handles.
  if(frameRequested(el)){wrapStandalone(el);return;}
  if(hostOwned(el)){fillSuppliedFrame(el);fill(el);return;}
  wrapStandalone(el);
 }
 function fillSuppliedFrame(el){
  var marked=document.documentElement.getAttribute('data-vi-sizing')==='host';
  var box=el.closest&&el.closest('[data-vi-sizing="host"]');
  var framed=false;
  try{framed=root.top!==root.self;}catch(e){framed=true;}
  if(!marked&&!box&&!framed)return;
  if(root.HTMLWidgets&&root.HTMLWidgets.shinyMode)return;
  var stop=box&&!framed&&!marked?box:document.body;
  var node=el.parentElement;
  while(node&&node!==document.documentElement){
    node.style.setProperty('width','100%','important');
    node.style.setProperty('height','100%','important');
    node.style.boxSizing='border-box';
    if(node===stop)break;
    node=node.parentElement;
  }
  if(framed||marked){
    document.documentElement.style.height='100%';
    document.body.style.height='100%';
    document.body.style.margin='0';
    document.body.style.boxSizing='border-box';
  }
 }
 function install(rootNode){
  var scope=rootNode&&rootNode.querySelectorAll?rootNode:document;
  styleOnce();
  scope.querySelectorAll('.vi-layout, .vi-layout-grid').forEach(installBoard);
  scope.querySelectorAll('[data-vi-tabs], .vi-tabs').forEach(installTabs);
  scope.querySelectorAll('details').forEach(installSection);
  scope.querySelectorAll('.plotengine').forEach(prepare);
 }
 function capture(){
  var hosts=[...document.querySelectorAll('.vi-resize-host')].map(function(host,i){
    return {id:host.id||('host-'+i),width:Math.round(host.offsetWidth),height:Math.round(host.offsetHeight)};
  });
  var boards=[...document.querySelectorAll('.vi-layout, .vi-layout-grid')].map(function(board,i){
    var cols=tracks(getComputedStyle(board).gridTemplateColumns);
    var widths;
    if(board.dataset.viPhone==='1'&&board.dataset.viUserColumns){
      widths=board.dataset.viUserColumns.trim().split(/\s+/).map(parseFloat);
      if(!widths.length||widths.some(function(n){return !isFinite(n)||n<=0;}))widths=null;
    }
    if(!widths){
      var sum=cols.reduce(function(a,b){return a+b;},0)||1;
      widths=cols.map(function(v){return Math.round(v/sum*cols.length*1000)/1000;});
    }
    var items=panels(board).map(function(panel){
      var rect=panel.getBoundingClientRect();
      return {id:panel.getAttribute('data-vi-panel'),width:Math.round(rect.width),height:Math.round(rect.height)};
    });
    return {id:board.id||('board-'+i),widths:widths,panels:items};
  });
  return {version:1,hosts:hosts,boards:boards};
 }
 var pe=root.PlotEngine||{};
 pe.sizing={prepare:prepare,install:install,capture:capture};
 root.PlotEngine=pe;
 function boot(){install(document);}
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',boot);
 else boot();
})(window);
