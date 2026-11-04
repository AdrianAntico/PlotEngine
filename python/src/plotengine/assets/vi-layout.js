/* Layout-only host adapter. Chart specifications and native renderer remain authoritative. */
(function(root){'use strict';
 const busy=new WeakSet();
 async function apply(message){
  const board=document.getElementById(message.id),vi=root.PlotEngine;
  if(!board||!board.matches('.vi-layout,.vi-layout-grid'))throw Error('VI_LAYOUT_TARGET: mounted board unavailable');
  if(busy.has(board))throw Error('VI_LAYOUT_PENDING: board resize is still pending');
  const panels=[...board.children].filter(e=>e.hasAttribute('data-vi-panel')).map(e=>e.getAttribute('data-vi-panel'));
  if(JSON.stringify(panels)!==JSON.stringify(message.panels))throw Error('VI_LAYOUT_CONTEXT: panel identities changed');
  const nodes=[...board.querySelectorAll('.plotengine')];
  const before=nodes.map(el=>{const r=el.getBoundingClientRect();return {el,chart:vi.getChart(el.id),width:r.width,height:r.height};});
  if(before.some(x=>!x.chart||x.chart.isDisposed()))throw Error('VI_LAYOUT_CONTEXT: chart instance unavailable');
  const aspectPlans=[];
  if(Object.prototype.hasOwnProperty.call(message,'aspects')){
   const ratios=Array.isArray(message.aspects)&&message.aspects.length===0?{}:message.aspects;
   if(!ratios||typeof ratios!=='object'||Array.isArray(ratios)||Object.keys(ratios).some(key=>!panels.includes(key)||typeof ratios[key]!=='number'||!Number.isFinite(ratios[key])||ratios[key]<=0))throw Error('VI_LAYOUT_ASPECT: positive ratios for existing leaf panels required');
   [...board.children].filter(e=>e.hasAttribute('data-vi-panel')).forEach(cell=>{
    const ratio=ratios[cell.getAttribute('data-vi-panel')],viewport=[...cell.children].find(e=>e.classList.contains('vi-layout-viewport'));
    if(ratio!==undefined&&cell.querySelectorAll('.plotengine').length!==1)throw Error('VI_LAYOUT_ASPECT: apply aspect to a leaf chart');
    aspectPlans.push({cell,viewport,ratio});
   });
  }
  busy.add(board);
  try{
   let style=document.getElementById(message.id+'-placement');
   if(!style){style=document.createElement('style');style.id=message.id+'-placement';document.body.appendChild(style);}
   style.textContent=message.css;
   aspectPlans.forEach(plan=>{
    let viewport=plan.viewport;
    if(plan.ratio===undefined){
     if(viewport){while(viewport.firstChild)plan.cell.insertBefore(viewport.firstChild,viewport);viewport.remove();}
    }else{
     if(!viewport){viewport=document.createElement('div');viewport.className='vi-layout-viewport';while(plan.cell.firstChild)viewport.appendChild(plan.cell.firstChild);plan.cell.appendChild(viewport);}
     viewport.style.aspectRatio=String(plan.ratio);
    }
   });
   const outputs=await Promise.all(before.map(x=>{
    const r=x.el.getBoundingClientRect(),changed=x.el.clientWidth!==x.chart.getWidth()||x.el.clientHeight!==x.chart.getHeight();
    if(!changed)return {id:x.el.id,changed:false,paint:'not-required'};
    if(r.width<=0||r.height<=0)return {id:x.el.id,changed:true,paint:'deferred-hidden'};
    return new Promise((resolve,reject)=>{
     let timer;
     const clean=()=>{clearTimeout(timer);x.chart.off('finished',done);};
     const done=()=>{if(x.chart.getWidth()!==Math.round(x.el.clientWidth)||x.chart.getHeight()!==Math.round(x.el.clientHeight))return;clean();if(vi.getChart(x.el.id)!==x.chart)return reject(Error('VI_LAYOUT_CONTEXT: chart instance changed'));
      resolve({id:x.el.id,changed:true,paint:'native-finished',width:x.chart.getWidth(),height:x.chart.getHeight()});};
     x.chart.on('finished',done);
     timer=setTimeout(()=>{clean();reject(Error('VI_LAYOUT_PAINT_TIMEOUT: '+x.el.id));},message.timeout_ms||10000);
     try{vi.instance(x.el).resize();}catch(e){clean();reject(e);}
    });
   }));
   return {status:'applied',layout_id:message.id,outputs:outputs};
  }finally{busy.delete(board);}
 }
 root.VILayout={apply:apply};
 function shiny(){if(!root.Shiny||root.__viLayoutShiny)return;root.__viLayoutShiny=true;
  root.Shiny.addCustomMessageHandler('vi-layout',async message=>{
   let receipt;try{receipt=await apply(message);}catch(e){receipt={status:'failed',error:String(e.message||e)};}
   root.Shiny.setInputValue(message.id+'_layout',Object.assign({request:message.request},receipt),{priority:'event'});
  });}
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',shiny);else shiny();
 if(root.jQuery)root.jQuery(document).on('shiny:connected',shiny);
})(window);
