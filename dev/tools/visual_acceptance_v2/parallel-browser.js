async page=>{
 const results=[];
 for(const host of ['python','r']){
  await page.setViewportSize({width:1200,height:760});
  await page.goto('http://127.0.0.1:8876/'+host+'/parallel-dense.html');
  await page.waitForSelector('[_echarts_instance_]');
  const original=await page.evaluate(()=>JSON.stringify(echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')).getOption().dataset));
  for(const width of [1200,768,390,320,1200]){
   await page.setViewportSize({width,height:760});await page.waitForTimeout(350);
   const state=await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption();return{layout:o.parallel[0].layout,axes:o.parallelAxis.length,data:JSON.stringify(o.dataset),overflow:document.documentElement.scrollWidth>innerWidth};});
   results.push({host,width,...state,data:undefined,dataUnchanged:original===state.data});
   await page.screenshot({path:'output/playwright/visual-v2/parallel-'+host+'-'+width+'.png'});
  }
  await page.setViewportSize({width:390,height:760});await page.waitForTimeout(300);
  // Exercise native brushing by dragging on the first horizontal axis.
  await page.mouse.move(185,190);await page.mouse.down();await page.mouse.move(260,190,{steps:12});await page.mouse.up();await page.waitForTimeout(200);
  results.push({host,brush:await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]'));return c.getModel().getComponent('parallelAxis',0).activeIntervals;})});
 }
 return results;
}
