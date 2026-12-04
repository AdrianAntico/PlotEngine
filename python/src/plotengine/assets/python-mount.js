/* Language host adapter only. The canonical VI/ECharts renderer is unchanged. */
(function(root){'use strict';
 const mountedInitialization=new WeakMap();
 function pathKeys(path){return Array.isArray(path)?path:String(path).split('.');}
 function pathList(paths){if(paths==null)return [];if(typeof paths==='string')return [paths.split('.')];if(!Array.isArray(paths))throw Error('VI_CALLBACK: eval paths required');return paths.map(pathKeys);}
 function revive(v,paths){pathList(paths).forEach(path=>{let at=v;for(let i=0;i<path.length-1;i++)at=at[path[i]];const key=path[path.length-1],node=at[key];if(typeof node==='function')return;const compile=root.PlotEngine&&root.PlotEngine.compileAuthorized;if(typeof compile!=='function')throw Error('VI_CALLBACK: shared authorization required');Object.defineProperty(at,key,{value:compile(node),writable:true,enumerable:true,configurable:true});});return v;}
 function restoreView(id,x){if(x.view_state){const v=x.view_state;if(v.version!==1||!Array.isArray(v.selection)||v.selection.some(k=>typeof k!=='string'))throw Error('VI_VIEW_STATE: unsupported saved selection');root.PlotEngine.select(id,v.selection,{replace:true});}}
 function requestFrame(el){if(!el||!el.closest)return;if(el.closest('[data-vi-resize="off"],[data-vi-sizing="host"],.vi-resize-host,.vi-layout,.vi-layout-grid,[data-vi-panel],[data-vi-tabs]'))return;if(document.documentElement.getAttribute('data-vi-sizing')==='host')return;el.setAttribute('data-vi-resize','frame');}
 function bindFrames(el,x){const vi=root.PlotEngine;if(x.frame_wire)vi.registerFrames(el,x.frame_wire,x);else if(x.frames)vi.registerFrames(el,{contract:'plotengine.update',version:'1.0.0',op:'frames',spec:x.frames},x);if(x.frame_ops&&x.frame_ops.length)vi.restyleFrames(el,{contract:'plotengine.update',version:'1.0.0',op:'frame_style',ops:x.frame_ops});restoreView(el,x);}
 function mount(el,x){requestFrame(el);const vi=root.PlotEngine;if(!vi||typeof vi.mount!=='function')throw Error('VI_PYTHON: shared mount required');if(typeof vi.attach!=='function')throw Error('VI_PYTHON: load the vi-live.js bridge from PlotEngine.Assets before mounting');vi.mount(el,x);const initial={renderer:el.getAttribute('data-vi-renderer')||'canvas',theme:el.getAttribute('data-vi-theme')||''};['init','registerTheme'].forEach(key=>{if(Object.prototype.hasOwnProperty.call(x.controls||{},key))initial[key]=x.controls[key];});mountedInitialization.set(el,initial);vi.attach(el,x.controls||{},x.metadata===undefined?null:x.metadata);bindFrames(el,x);}
 function installFrames(id,x){bindFrames(id,x);}
 function updateControls(vi,id,authored){const c=Object.assign({},authored||{}),mounted=mountedInitialization.get(document.getElementById(id))||{};['renderer','theme','init','registerTheme'].forEach(key=>{if(!Object.prototype.hasOwnProperty.call(c,key)&&Object.prototype.hasOwnProperty.call(mounted,key))c[key]=mounted[key];});return c;}
 function apply(command){const vi=root.PlotEngine,ids=[...document.querySelectorAll('.plotengine')].map(e=>e.id),id=ids[command.index||0];
  if(command.op==='layout')return root.VILayout.apply(command.placement).then(receipt=>{
   // Keep native layout paint facts, but use the existing host output grammar.
   const outputs=receipt.outputs.map(output=>{
    const index=ids.indexOf(output.id);
    if(index<0)throw Error('VI_LAYOUT_TARGET: output is outside this mounted display');
    return Object.assign({},output,{index:index,state:vi.state(output.id,!!command.include_option),layout:output});
   });
   return Object.assign({},receipt,{outputs:outputs});
  });
  if(!id)throw Error('VI_TARGET: chart index unavailable');
  if(command.op==='chart'){const x=revive(command.chart,command.chart.evals);vi.updateMany([{id:id,option:x.option,controls:updateControls(vi,id,x.controls),metadata:x.metadata,preserve:true}]);installFrames(id,x);}
  else if(command.op==='many'){vi.updateMany(command.charts.map(c=>{const x=revive(c.chart,c.chart.evals);return{id:ids[c.index],option:x.option,controls:updateControls(vi,ids[c.index],x.controls),metadata:x.metadata,preserve:true};}));command.charts.forEach(c=>installFrames(ids[c.index],c.chart));const outputs=command.charts.map(c=>({index:c.index,state:vi.state(ids[c.index],!!command.include_option)}));return Object.assign({},outputs[0].state,{index:outputs[0].index,outputs:outputs});}
  else if(command.op==='frame_style')vi.restyleFrames(id,{contract:'plotengine.update',version:'1.0.0',op:'frame_style',ops:command.ops,size:command.size});
  else if(command.op==='style'){
   let option=command.option;
   // ECharts retains its previous media list for []. A neutral, always-matched
   // query retires that list through its public option API, without a reset.
   if(Array.isArray(option.media)&&option.media.length===0)option=Object.assign({},option,{media:[{query:{minWidth:0},option:{}}]});
   vi.apply({contract:'plotengine.update',version:'1.0.0',id:id,op:'patch',option:option,settings:command.settings||{},size:command.size,metadata_known:command.metadata!=null,metadata:command.metadata});
  }
  else if(command.op==='events')vi.apply({contract:'plotengine.update',version:'1.0.0',id:id,op:'events',on:command.on});
  else if(command.op==='patch')vi.update(id,revive(command.option),command.settings||{});
  else if(command.op==='append')vi.append(id,command.params);
  else if(command.op==='action')vi.action(id,command.action);
  else if(command.op==='seek')vi.seek(id,command.frame);
  else if(command.op==='play')vi.play(id,command.settings);
  else if(command.op==='pause')vi.pause(id);
  else if(command.op==='select')vi.select(id,command.keys,command.settings);
  else if(command.op!=='state')throw Error('VI_COMMAND: unsupported operation');
  return Object.assign({},vi.state(id,!!command.include_option),{index:command.index||0});
 }
 function bindTabs(scope){(scope||document).querySelectorAll('[data-vi-tabs]').forEach(group=>{if(group.dataset.viTabsBound)return;group.dataset.viTabsBound='1';const tabs=[...group.querySelectorAll(':scope > [role=tablist] > [role=tab]')];function choose(i){tabs.forEach((b,j)=>{b.setAttribute('aria-selected',String(i===j));b.tabIndex=i===j?0:-1;document.getElementById(b.getAttribute('aria-controls')).hidden=i!==j;});requestAnimationFrame(()=>window.dispatchEvent(new Event('resize')));}
 tabs.forEach((b,i)=>{b.addEventListener('click',()=>choose(i));b.addEventListener('keydown',e=>{let n=i;if(e.key==='ArrowRight')n=(i+1)%tabs.length;else if(e.key==='ArrowLeft')n=(i+tabs.length-1)%tabs.length;else if(e.key==='Home')n=0;else if(e.key==='End')n=tabs.length-1;else return;e.preventDefault();choose(n);tabs[n].focus();});});});}
 function install(scope){const node=scope&&scope.querySelectorAll?scope:document;if(root.PlotEngine&&root.PlotEngine.sizing&&typeof root.PlotEngine.sizing.install==='function')root.PlotEngine.sizing.install(node);bindTabs(node);node.querySelectorAll('details').forEach(function(item){if(item.dataset.viDetailsBound)return;item.dataset.viDetailsBound='1';item.addEventListener('toggle',function(){window.dispatchEvent(new Event('resize'));});});}
 root.VIPython={mount:mount,revive:revive,apply:apply,install:install};
 document.addEventListener('DOMContentLoaded',()=>{const tag=document.getElementById('vi-python-data');if(!tag)return;const payload=JSON.parse(tag.textContent);tag.remove();payload.charts.forEach(c=>{const el=document.getElementById(c.id);try{mount(el,revive(c.value,c.value.evals));}catch(e){if(el){const message=String(e&&e.message||e);el.setAttribute('data-vi-render',message.indexOf('VI_CALLBACK')>=0?'VI_CALLBACK':'VI_RENDER_INIT');el.setAttribute('data-vi-error',message);}throw e;}});
 bindTabs(document);
 if(payload.live){const base=payload.live;const post=(kind,value)=>fetch(base+'/'+kind,{method:'POST',headers:{'Content-Type':'application/json'},body:root.PlotEngine.serializeState(value)});
 const ids=payload.charts.map(c=>c.id),forwarded=new WeakSet();function bindEvents(){ids.forEach((id,index)=>{const c=root.PlotEngine.getChart(id);if(forwarded.has(c))return;forwarded.add(c);[['click','click'],['viselectionchanged','viSelection']].forEach(([event,kind])=>c.on(event,p=>post('event',{index:index,event:kind,name:p.name,value:p.value,selection:p.selection})));});}bindEvents();ids.forEach((id,index)=>post('ready',{index:index,state:root.PlotEngine.state(id)}));
 (async function poll(){while(true){try{const response=await fetch(base+'/events');if(response.status===410)return;const commands=await response.json();for(const command of commands){try{revive(command,command.evals);const state=await apply(command);bindEvents();await post('ack',{sequence:command.sequence,ok:command.op==='state'||(state.status!=='failed'&&state.status!=='refused'),state:state});}catch(e){await post('ack',{sequence:command.sequence,ok:false,error:String(e.message||e)});}}}catch(e){await new Promise(r=>setTimeout(r,500));}}})();}
 });
})(window);
