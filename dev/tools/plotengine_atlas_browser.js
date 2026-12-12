async page => {
 const reports=[];
 for(const item of CASES){const report={id:item.id,sizes:[]};
 try{
  await page.setViewportSize({width:1120,height:2400});await page.goto(item.url);
  await page.waitForFunction(()=>{const walk=w=>{let out=[];if(w.echarts)for(const e of w.document.querySelectorAll('[_echarts_instance_]')){const c=w.echarts.getInstanceByDom(e);if(c&&c.getModel()?.getSeries()?.length)out.push(c);}for(const f of w.document.querySelectorAll('iframe'))try{out=out.concat(walk(f.contentWindow));}catch(e){}return out;};window.__charts=walk(window);return __charts.length>0;},null,{timeout:20000});
  await page.evaluate(()=>{window.__proof={ids:__charts.map(c=>c.id),events:__charts.map(()=>[])};__charts.forEach((c,i)=>c.on('finished',()=>__proof.events[i].push({width:c.getWidth(),height:c.getHeight(),viewport:innerWidth})));});
  for(const width of [1140,390,768,1100]){
   await page.setViewportSize({width,height:2400});
   await page.waitForFunction(w=>__charts.every((c,i)=>__proof.events[i].some(e=>e.viewport===w&&e.width===c.getWidth()&&e.height===c.getHeight())),width,{timeout:20000});
   report.sizes.push(await page.evaluate(()=>({viewport:innerWidth,ids:__charts.map(c=>c.id),overflow:document.documentElement.scrollWidth>innerWidth,charts:__charts.map(c=>({width:c.getWidth(),height:c.getHeight(),series:c.getModel().getSeries().map(s=>({type:s.subType,count:s.getData().count()})),nativeInk:c.getZr().storage.getDisplayList().length}))})));
   if(width===1140||width===390){
    const clip=await page.evaluate(()=>{const boxes=__charts.map(c=>{const e=c.getDom();let r=e.getBoundingClientRect(),x=r.left,y=r.top,w=e.ownerDocument.defaultView;while(w!==window&&w.frameElement){const fr=w.frameElement.getBoundingClientRect();x+=fr.left;y+=fr.top;w=w.parent;}return{x:x+scrollX,y:y+scrollY,right:x+scrollX+r.width,bottom:y+scrollY+r.height};});const x=Math.max(0,Math.floor(Math.min(...boxes.map(b=>b.x)))),y=Math.max(0,Math.floor(Math.min(...boxes.map(b=>b.y))));return{x,y,width:Math.ceil(Math.max(...boxes.map(b=>b.right)))-x,height:Math.ceil(Math.max(...boxes.map(b=>b.bottom)))-y};});
    await page.screenshot({path:OUT+'/'+item.id+'-'+width+'.png',clip,fullPage:true});
   }
  }
  if(report.sizes.some(s=>s.overflow))throw Error('horizontal overflow');
  if(report.sizes.some(s=>JSON.stringify(s.ids)!==JSON.stringify(report.sizes[0].ids)))throw Error('engine identity changed');
  report.status='PASS';
 }catch(e){report.status='FAIL';report.error=String(e);}
 reports.push(report);
 }
 await page.evaluate(r=>window.__atlasResult=r,reports);
}
