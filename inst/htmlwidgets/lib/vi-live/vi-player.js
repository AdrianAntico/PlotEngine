/* Supplied-frame controls over the existing VI chart/update lifecycle. */
(function(root){'use strict';
 var active=new Map(),groups=new Map(),observer=null;
 function group(c){return groups.get(c.group);}
 function state(el){var c=active.get(el);if(!c)return null;var g=group(c);return{id:c.spec.id,index:c.index+1,key:c.desynced?null:c.spec.keys[c.index],label:c.spec.labels[c.index],count:c.spec.frames.length,playing:!!g.playing,interval:g.interval,loop:g.loop,in_sync:!c.desynced,error:c.error||null};}
 function metadataKey(m){var f=m&&(m.frame||(m.nodes&&m.nodes.frame));return f?JSON.stringify(f.key):null;}
 function reserve(c){if(!c.ui)return;var h=c.ui.getBoundingClientRect().height+4;c.el.style.height=c.height?('calc('+c.height+' - '+h+'px)'):Math.max(40,c.originalPixels-h)+'px';}
 function refresh(c){if(!c.ui)return;var s=state(c.el);c.select.value=c.desynced?'':String(c.index);c.slider.value=String(c.index+1);c.slider.setAttribute('aria-valuetext',s.label);c.play.textContent=s.playing?'Pause':'Play';c.play.setAttribute('aria-pressed',String(s.playing));c.prev.disabled=!s.loop&&c.index===0;c.next.disabled=!s.loop&&c.index===s.count-1;c.status.textContent=c.error|| (c.desynced?'Current chart outside registered frames':('Frame '+s.index+' of '+s.count+': '+s.label));}
 function changed(g,notify){g.members.forEach(function(c){refresh(c);if(notify!==false)c.backend.emit(c.el);});}
 function pause(c){var g=group(c);if(g.timer!==null)root.clearTimeout(g.timer);g.timer=null;g.playing=false;changed(g);return state(c.el);}
 function seek(c,index){if(!Number.isInteger(index)||index<1||index>c.spec.frames.length)throw Error('VI_PLAYBACK_INDEX: one-based supplied frame required');var g=group(c);if(g.busy)throw Error('VI_PLAYBACK_BUSY: frame update already applying');var key=c.spec.keys[index-1],plans=[];
  g.members.forEach(function(m){var i=m.spec.keys.indexOf(key);if(i<0)throw Error('VI_PLAYBACK_KEY: linked view lacks supplied frame; register an explicit empty state');plans.push({c:m,index:i,prior:m.index});});
  var updates=plans.map(function(p){var f=p.c.spec.frames[p.index];return{id:p.c.el.id,option:f.widget.option,controls:f.widget.controls,metadata:f.metadata,preserve:true,player_frame:p.c.spec.id};});
  plans.forEach(function(p){p.c.index=p.index;p.c.desynced=false;p.c.error=null;});g.busy=true;
  try{c.backend.update(updates);g.key=key;}
  catch(e){plans.forEach(function(p){var s=p.c.backend.state(p.c.el);if(!s.batch||s.batch.applied.indexOf(p.c.el.id)<0){p.c.index=p.prior;p.c.desynced=true;}p.c.error=String(e.message||e);});pause(c);throw e;}
  finally{g.busy=false;changed(g,false);}return state(c.el);
 }
 function play(c,options){options=options||{};var g=group(c);if(options.interval!=null){if(typeof options.interval!=='number'||!isFinite(options.interval)||options.interval<16)throw Error('VI_PLAYBACK_INTERVAL: at least16milliseconds required');g.interval=options.interval;}
  if(options.loop!=null){if(typeof options.loop!=='boolean')throw Error('VI_PLAYBACK_LOOP: logical setting required');g.loop=options.loop;}
  if(g.timer!==null)root.clearTimeout(g.timer);g.timer=null;if(c.desynced)seek(c,c.index+1);if(c.index===c.spec.frames.length-1&&!g.loop)seek(c,1);g.playing=true;g.driver=c;
  function tick(){g.timer=null;if(!g.playing||!g.members.size)return;var driver=g.members.has(g.driver)?g.driver:g.members.values().next().value;var i=driver.index+2;if(i>driver.spec.frames.length){if(!g.loop){pause(driver);return;}i=1;}try{seek(driver,i);}catch(e){return;}if(g.playing)g.timer=root.setTimeout(tick,g.interval);}
  g.timer=root.setTimeout(tick,g.interval);changed(g);return state(c.el);
 }
 function dispose(c){var g=group(c);if(c.resize)c.resize.disconnect();if(c.abort)c.abort.abort();if(c.ui)c.ui.remove();c.el.style.height=c.height;if(g){g.members.delete(c);if(!g.members.size){if(g.timer!==null)root.clearTimeout(g.timer);groups.delete(c.group);}else if(g.driver===c)g.driver=g.members.values().next().value;}active.delete(c.el);}
 function requireController(el){var c=active.get(el);if(!c)throw Error('VI_PLAYBACK: register supplied frames first');return c;}
 function controls(c){var ui=document.createElement('div');ui.className='vi-frame-controls';ui.setAttribute('role','group');ui.setAttribute('aria-label','Supplied frame navigation');ui.style.cssText='display:flex;gap:6px;align-items:center;flex-wrap:wrap;box-sizing:border-box;min-height:36px;font:inherit;';var abort=new AbortController();c.abort=abort;c.ui=ui;
  function bind(el,event,fn){el.addEventListener(event,function(){try{fn();}catch(e){c.error=String(e.message||e);refresh(c);}},{signal:abort.signal});}
  function button(text,label,fn){var b=document.createElement('button');b.type='button';b.textContent=text;b.setAttribute('aria-label',label);ui.appendChild(b);bind(b,'click',fn);return b;}
  c.prev=button('Previous','Previous supplied frame',function(){var i=c.index?c.index:c.spec.frames.length;seek(c,i);});c.play=button('Play','Play or pause supplied frames',function(){if(group(c).playing)pause(c);else play(c);});c.next=button('Next','Next supplied frame',function(){seek(c,(c.index+1)%c.spec.frames.length+1);});
  c.select=document.createElement('select');c.select.setAttribute('aria-label','Supplied frame');c.select.style.maxWidth='260px';c.spec.labels.forEach(function(label,i){var o=document.createElement('option');o.value=String(i);o.textContent=label;c.select.appendChild(o);});ui.appendChild(c.select);bind(c.select,'change',function(){var i=Number(c.select.value)+1;pause(c);seek(c,i);});
  c.slider=document.createElement('input');c.slider.type='range';c.slider.min='1';c.slider.max=String(c.spec.frames.length);c.slider.step='1';c.slider.setAttribute('aria-label','Supplied frame position');ui.appendChild(c.slider);bind(c.slider,'input',function(){var i=Number(c.slider.value);pause(c);seek(c,i);});
  c.status=document.createElement('span');c.status.setAttribute('role','status');c.status.setAttribute('aria-live','polite');c.status.style.cssText='font-size:.85em;';ui.appendChild(c.status);c.el.before(ui);reserve(c);if(root.ResizeObserver){c.resize=new ResizeObserver(function(){reserve(c);});c.resize.observe(ui);}refresh(c);
 }
 root.VIPlayer={
 attach:function(el,spec,initial,backend){if(!spec||!Array.isArray(spec.frames)||!spec.frames.length||!Array.isArray(spec.keys)||new Set(spec.keys).size!==spec.frames.length||spec.keys.length!==spec.frames.length||!Array.isArray(spec.labels)||spec.labels.length!==spec.frames.length)throw Error('VI_PLAYBACK: aligned unique frame keys, labels and options required');
  spec.frames.forEach(function(f){if(!f.widget){if(!initial)throw Error('VI_PLAYBACK: missing frame option');f.widget=initial;}if(!f.widget.controls)f.widget.controls=spec.controls||{};if(!f.widget.option)throw Error('VI_PLAYBACK: native option required');});if(!Number.isInteger(spec.index)||spec.index<1||spec.index>spec.frames.length)throw Error('VI_PLAYBACK_INDEX: initial supplied frame required');
  active.forEach(function(v){if(!v.el.isConnected)dispose(v);});var id=spec.group||('vi-player-'+el.id),g=groups.get(id),index=g&&g.key?spec.keys.indexOf(g.key):spec.index-1;if(index<0)throw Error('VI_PLAYBACK_KEY: initial linked key unavailable');var old=active.get(el);if(old)dispose(old);g=groups.get(id);if(!g){g={members:new Set(),key:null,playing:false,timer:null,interval:spec.interval,loop:spec.loop,busy:false};groups.set(id,g);}
  var c={el:el,spec:spec,index:index,group:id,backend:backend,error:null,height:el.style.height,originalPixels:el.clientHeight,desynced:false};active.set(el,c);g.members.add(c);if(!g.key)g.key=spec.keys[index];if(spec.show_controls)controls(c);
  if(!observer){observer=new MutationObserver(function(){active.forEach(function(v){if(!v.el.isConnected)dispose(v);});});observer.observe(document.documentElement,{childList:true,subtree:true});}
  if(!initial||index!==spec.index-1)seek(c,index+1);else changed(g);if(spec.autoplay)play(c);return state(el);
 },state:state,has:function(el){return active.has(el);},pause:function(el){return pause(requireController(el));},play:function(el,options){return play(requireController(el),options);},seek:function(el,index){return seek(requireController(el),index);},
 synchronize:function(el,metadata){var c=active.get(el);if(!c)return;var key=metadataKey(metadata),i=c.spec.frames.findIndex(function(f){return key!==null&&metadataKey(f.metadata)===key;});if(i<0)c.desynced=true;else{c.index=i;c.desynced=false;group(c).key=c.spec.keys[i];}refresh(c);},
 dispose:function(el){var c=active.get(el);if(c)dispose(c);}
 };
})(window);
