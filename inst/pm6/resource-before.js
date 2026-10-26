async(page)=>{
const checks=[],errors=[],measurements=[];page.on('pageerror',e=>errors.push(e.message));const cdp=await page.context().newCDPSession(page);
for(const family of ['ordinary','spatial']){
 await page.goto('http://127.0.0.1:28060/baseline/'+family+'/index.html');await page.waitForFunction(()=>window.echarts&&document.querySelector('.visualizationintelligence')&&echarts.getInstanceByDom(document.querySelector('.visualizationintelligence')));
 await page.evaluate(()=>{const base=document.querySelector('.visualizationintelligence');window.viFixture={raw:document.querySelector('script[type="application/json"][data-for]').textContent,classes:base.className.replace(/html-widget-static-bound/g,''),ids:[],next:0};});
 const checkpoints=[];await cdp.send('HeapProfiler.collectGarbage');checkpoints.push({batch:0,heap:await cdp.send('Runtime.getHeapUsage'),dom:await cdp.send('Memory.getDOMCounters')});
 for(let batch=1;batch<=4;batch++){
  const result=await page.evaluate(async({batch,family})=>{const f=window.viFixture,start=performance.now(),n=family==='spatial'?2:10;for(let i=0;i<n;i++){const wrap=document.createElement('div'),el=document.createElement('div'),script=document.createElement('script');el.id='vi-resource-'+(++f.next);el.className=f.classes;el.style.cssText='width:600px;height:320px';script.type='application/json';script.dataset.for=el.id;script.textContent=f.raw;wrap.append(el,script);document.body.append(wrap);HTMLWidgets.staticRender();const c=echarts.getInstanceByDom(el);if(!c)throw Error('actual widget mount failed');f.ids.push(c.id);wrap.remove();await new Promise(r=>setTimeout(r,0));}return {cycles:f.next,live_removed:f.ids.filter(id=>!!echarts.getInstanceById(id)).length,elapsed_ms:performance.now()-start};},{batch,family});
  await cdp.send('HeapProfiler.collectGarbage');checkpoints.push({batch,...result,heap:await cdp.send('Runtime.getHeapUsage'),dom:await cdp.send('Memory.getDOMCounters')});
 }
 measurements.push({family,checkpoints});checks.push({name:family+' baseline retained removed engines observed',pass:checkpoints.at(-1).live_removed===checkpoints.at(-1).cycles});
}
return {source_sha:'be054b8593c0cc8644b3ef38b12375b036e5dcc5',pass:checks.every(x=>x.pass)&&!errors.length,checks,errors,measurements,scope:'Baseline adverse observation, not a stability pass; forced-GC checkpoints and global engine registry.'};}