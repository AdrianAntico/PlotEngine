async page=>{
 const results=[],errors=[];page.on('pageerror',e=>errors.push(String(e)));
 for(const host of ['r','python'])for(const name of ['vectors-planar','ternary','points3d-common','parallel-dense','treemap-minimal','lines-grouped-minimal'])for(const width of [1200,390]){
  await page.setViewportSize({width,height:800});await page.goto(`http://127.0.0.1:8876/.qualification/closure/browser/verified/${host}/${name}/index.html`);await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(name.includes('3d')?1800:500);
  const state=await page.evaluate(()=>Array.from(document.querySelectorAll('[_echarts_instance_]')).map(node=>{const c=echarts.getInstanceByDom(node),o=c.getOption();return {background:o.backgroundColor,grid:o.grid,series:o.series.map(s=>({id:s.id,type:s.type,data:s.data})),toolbox:o.toolbox,overflow:document.documentElement.scrollWidth>innerWidth};}));
  results.push({host,name,width,state});await page.screenshot({path:`output/playwright/closure/verified-${host}-${name}-${width}.png`,fullPage:true});
  // Real native legend action, followed by restore; values must remain unchanged.
  if(name==='parallel-dense')results.push(await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption(),n=o.legend?.[0]?.data?.[0];const before=JSON.stringify(o.series.map(s=>s.data));if(n)c.dispatchAction({type:'legendToggleSelect',name:typeof n==='string'?n:n.name});c.dispatchAction({type:'restore'});return {restoreValuesUnchanged:before===JSON.stringify(c.getOption().series.map(s=>s.data))};}));
 }
 await page.setViewportSize({width:390,height:800});await page.goto('http://127.0.0.1:8876/.qualification/closure/browser/verified/r/points3d-nocturne/index.html');await page.waitForTimeout(1800);await page.screenshot({path:'output/playwright/closure/verified-r-points3d-nocturne-390.png',fullPage:true});
 return {results,errors};
}
