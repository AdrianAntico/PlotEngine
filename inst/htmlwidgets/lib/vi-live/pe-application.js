/* Connected Applications. A host owns one mounted report, including its readers. */
(() => {
  'use strict';
  const owners = new WeakMap();
  let sequence = 0;
  function mount(host, record) {
    if (!(host instanceof HTMLElement) || !host.isConnected || owners.has(host) || host.children.length)
      throw Error('Provide an empty, connected application element. Dispose an existing mount first.');
    if (record?.contract !== 'plotengine.mount' || record.version !== '1.0.0' ||
        typeof record.markup !== 'string' || !Array.isArray(record.charts))
      throw Error('Supply a trusted PlotEngine Mount record.');
    const adapter = window.VIPython || window.VIR;
    const prefix = 'pe-app-'+(++sequence)+'-';
    const fragment = document.createElement('template');
    fragment.innerHTML = record.markup;
    const ids = new Map();
    for (const el of fragment.content.querySelectorAll('[id]')) {
      ids.set(el.id,prefix+el.id);
      el.id=prefix+el.id;
    }
    for (const el of fragment.content.querySelectorAll('[aria-controls],[aria-labelledby]'))
      for (const attr of ['aria-controls','aria-labelledby'])
        if (el.hasAttribute(attr)) el.setAttribute(attr,el.getAttribute(attr).split(' ').map(v=>ids.get(v)||v).join(' '));
    for (const style of fragment.content.querySelectorAll('style'))
      style.textContent=style.textContent.replace(/#([\w-]+)/g,(token,id)=>ids.has(id)?'#'+ids.get(id):token);
    const panels=[...fragment.content.querySelectorAll('iframe[data-pe-link]')];
    const table=panels.find(el=>el.dataset.peReader==='TableEngine');
    if (!table || panels.filter(el=>el.dataset.peReader==='TableEngine').length!==1)
      throw Error('Use a linked Display with one complete TableEngine table and link_by.');
    const charts=record.charts.map(({id,value})=>{
      const el=fragment.content.getElementById(ids.get(id));
      if (!el) throw Error('Chart missing from the mounted layout: '+id);
      return {el,value:structuredClone(value)};
    });
    let current=null, disposed=false, mode=null, resolve, reject;
    const ready=new Promise((yes,no)=>{resolve=yes;reject=no;});
    const listeners=new Set();
    function live(){if(disposed)throw Error('This application has been disposed.');}
    function post(frame,data){frame.contentWindow.postMessage({peDisplay:1,...data},'*');}
    function receive(event){
      const msg=event.data, frame=panels.find(f=>f.contentWindow===event.source);
      if(!frame || msg?.peReader!==1)return;
      if(msg.error){
        reject(Error(msg.error));
        host.dispatchEvent(new CustomEvent('plotengine:error',{detail:msg.error}));
      }
      if(msg.ready && mode)post(frame,{appearance:mode});
      if(frame!==table || !Array.isArray(msg.dimensions))return;
      current={count:msg.count,sums:msg.sums,dimensions:msg.dimensions};
      resolve(api);
      for(const fn of listeners)fn(structuredClone(current));
    }
    const observer=new ResizeObserver(entries=>{
      for(const {target} of entries){
        const chart=echarts.getInstanceByDom(target);
        if(chart && target.clientWidth && target.clientHeight &&
            (chart.getWidth()!==target.clientWidth || chart.getHeight()!==target.clientHeight))
          chart.resize({width:target.clientWidth,height:target.clientHeight});
      }
    });
    function chartAt(i){
      live();
      if(!Number.isInteger(i)||!charts[i])throw RangeError('Provide a zero-based chart index.');
      return echarts.getInstanceByDom(charts[i].el);
    }
    const api=Object.freeze({
      ready,
      inspect(){live();return structuredClone(current);},
      subscribe(fn){
        live();
        if(typeof fn!=='function')throw TypeError('Expected a selection callback.');
        listeners.add(fn);
        if(current)fn(structuredClone(current));
        return ()=>listeners.delete(fn);
      },
      select(key,values){
        live();
        if(!current)throw Error('Await application.ready before selecting.');
        if(!current.dimensions.some(d=>d.key===key))throw Error('Unknown linked field: '+key);
        if(values!==null && (!Array.isArray(values)||!values.every(v=>typeof v==='string'&&v.trim())))
          throw TypeError('Select an array of text keys, or null to clear.');
        if(table.dataset.peMultiple==='true')
          post(table,values===null?{key,select:null}:{key,brush:[...new Set(values)]});
        else {
          if(values!==null && values.length!==1)throw Error('Use link_selection="multiple" for sets.');
          post(table,{key,select:values===null?null:values[0]});
        }
      },
      update(index,style){
        const chart=chartAt(index);
        const allowed=['backgroundColor','color','textStyle','title','tooltip','grid','legend'];
        if(!style || typeof style!=='object'||!Object.keys(style).length||Object.keys(style).some(k=>!allowed.includes(k)))
          throw Error('Use title, tooltip, grid, legend, color, backgroundColor or textStyle. Remount for new data.');
        chart.setOption(style);
      },
      appearance(next){
        live();
        if(!['light','dark'].includes(next))throw Error('Choose light or dark.');
        mode=next;
        const dark=mode==='dark', bg=dark?'#101d31':'#ffffff', fg=dark?'#e2edff':'#132843';
        host.dataset.appearance=mode;
        host.style.setProperty('--pe-paper',bg);
        host.style.setProperty('--pe-ink',fg);
        charts.forEach((_,i)=>{
          const c=chartAt(i),o=c.getOption();
          const axis={axisLabel:{color:fg},nameTextStyle:{color:fg},splitLine:{lineStyle:{color:dark?'#33435b':'#d5dfeb'}}};
          const patch={backgroundColor:bg,textStyle:{color:fg},tooltip:{backgroundColor:bg,textStyle:{color:fg}},
            legend:{textStyle:{color:fg}},title:{textStyle:{color:fg}}};
          for(const k of ['xAxis','yAxis'])if(o[k])patch[k]=o[k].map(()=>axis);
          c.setOption(patch);
        });
        panels.forEach(f=>post(f,{appearance:mode}));
      },
      dispose(){
        if(disposed)return;
        disposed=true;
        if(!current)reject(Error('Disposed before the first selection.'));
        observer.disconnect();
        removeEventListener('message',receive);
        listeners.clear();
        for(const {el} of charts)echarts.getInstanceByDom(el)?.dispose();
        host.replaceChildren();
        delete host.dataset.appearance;
        for(const k of ['--pe-paper','--pe-ink'])host.style.removeProperty(k);
        owners.delete(host);
      }
    });
    owners.set(host,api);
    addEventListener('message',receive);
    try {
      const css=document.createElement('style');
      css.textContent=`
        :where([data-pe-application]) .vi-board{display:grid}
        :where([data-pe-application]) .vi-partition-body{position:relative;min-height:340px}
        :where([data-pe-application]) .vi-partition-body>iframe{position:absolute;inset:0}
        @media(max-width:640px){[data-pe-application] .vi-board{grid-template-columns:1fr!important}}
      `;
      host.setAttribute('data-pe-application','');
      host.append(css,fragment.content);
      adapter.install(host);
      for(const {el,value} of charts){
        adapter.mount(el,adapter.revive(value,value.evals));
        observer.observe(el);
      }
    }catch(error){ready.catch(()=>{});api.dispose();throw error;}
    return api;
  }
  // One entry per logical chart. Inactive surfaces are evicted oldest first.
  // The byte budget covers canvas backing pixels, not the JS heap.
  function chartCache({maxIdle=12, maxCanvasBytes=16*1024*1024}={}) {
    if (![maxIdle,maxCanvasBytes].every(n=>Number.isSafeInteger(n)&&n>=0))
      throw RangeError('Use nonnegative integer chart and canvas limits.');
    const active=new Map(), idle=new Map(), keys=new Map();
    let bytes=0;
    function destroy(entry){
      keys.delete(entry.key);
      entry.chart.dispose();
      entry.surface.remove();
    }
    function release(host){
      const entry=active.get(host);
      if(!entry)return;
      active.delete(host);
      entry.click=null;
      entry.surface.remove();
      entry.chart.dispatchAction({type:'hideTip'});
      entry.bytes=Array.from(entry.surface.querySelectorAll('canvas'))
        .reduce((sum,c)=>sum+c.width*c.height*4,0);
      idle.set(entry.key,entry);
      bytes+=entry.bytes;
      while(idle.size>maxIdle || bytes>maxCanvasBytes){
        const oldest=idle.values().next().value;
        idle.delete(oldest.key);
        bytes-=oldest.bytes;
        destroy(oldest);
      }
    }
    function show(host,key,revision,options,click){
      // Measure the content box before inserting the canvas. Avoid another
      // synchronous layout for initialization or a same-size revisit.
      const style=getComputedStyle(host);
      const width=host.clientWidth-parseFloat(style.paddingLeft)-parseFloat(style.paddingRight);
      const height=host.clientHeight-parseFloat(style.paddingTop)-parseFloat(style.paddingBottom);
      if(!host.isConnected || !(width>0 && height>0))
        throw Error('Show charts in a connected, sized element.');
      if(typeof key!=='string'||!key||typeof revision!=='string'||typeof options!=='function')
        throw TypeError('Supply a chart key, revision string and option builder.');
      let entry=keys.get(key);
      if(entry && !idle.has(key) && active.get(host)!==entry)
        throw Error('Use distinct keys for simultaneous charts.');
      if(active.has(host) && active.get(host)!==entry)release(host);
      entry=keys.get(key);
      if(entry){
        if(idle.delete(key))bytes-=entry.bytes;
      }else{
        const surface=document.createElement('div');
        surface.style.cssText='width:100%;height:100%';
        // A sized canvas can be initialized outside the document. Attach
        // only after the first synchronous draw has completed.
        entry={key,surface,chart:echarts.init(surface,null,{renderer:'canvas',width,height})};
        keys.set(key,entry);
        entry.chart.on('click',p=>entry.click?.(p));
      }
      active.set(host,entry);
      entry.click=click;
      const chart=entry.chart;
      try{
        if(chart.getWidth()!==width || chart.getHeight()!==height)
          chart.resize({width,height});
        if(entry.revision!==revision){
          chart.setOption(options(),{notMerge:true});
          entry.revision=revision;
        }
      }catch(error){active.delete(host);destroy(entry);throw error;}
      if(entry.surface.parentNode!==host)host.append(entry.surface);
      return chart;
    }
    function dispose(){
      for(const entry of keys.values())destroy(entry);
      active.clear();idle.clear();bytes=0;
    }
    return Object.freeze({show,release,dispose,has:key=>idle.has(key),
      inspect:()=>({active:active.size,parked:idle.size,bytes})});
  }
  window.PlotEngine.application=Object.freeze({mount,chartCache});
})();
