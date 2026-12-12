async page=>{
 const results=[];
 for(const host of ['r-final','python']) {
  await page.setViewportSize({width:768,height:800});
  await page.goto(`http://127.0.0.1:8876/.qualification/integration3/browser/${host}/surface-nocturne/index.html`);
  await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(700);
  const read=()=>page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption();return {view:o.grid3D[0].viewControl,data:JSON.stringify(o.series.map(s=>s.data)),id:c.id};});
  const before=await read();await page.mouse.move(350,350);await page.mouse.down();await page.mouse.move(450,390,{steps:10});await page.mouse.up();await page.waitForTimeout(600);
  const dragged=await read();const reset=page.getByRole('button',{name:'Reset the 3D camera to the authored view'});await reset.click();await page.waitForTimeout(600);const after=await read();
  results.push({host,kind:'camera',changed:before.view.alpha!==dragged.view.alpha||before.view.beta!==dragged.view.beta,sameInstance:before.id===after.id,dataUnchanged:before.data===after.data,before:before.view,dragged:dragged.view,after:after.view});
  await page.screenshot({path:`output/playwright/theme-v3-integration/${host}-surface-final-768.png`,fullPage:true});
  await page.goto(`http://127.0.0.1:8876/.qualification/integration3/browser/${host}/dates-nocturne/index.html`);await page.waitForSelector('[_echarts_instance_]');
  results.push(await page.evaluate(host=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption(),data=JSON.stringify(o.dataset);c.dispatchAction({type:'dataZoom',start:20,end:70});const zoom=c.getOption().dataZoom.map(z=>[z.start,z.end]);c.dispatchAction({type:'restore'});return {host,kind:'dates',zoom,restored:c.getOption().dataZoom.map(z=>[z.start,z.end]),dataUnchanged:data===JSON.stringify(c.getOption().dataset),image:c.getDataURL({type:'png'}).startsWith('data:image/png')};},host));
  await page.setViewportSize({width:390,height:800});await page.waitForTimeout(300);await page.screenshot({path:`output/playwright/theme-v3-integration/${host}-dates-final-390.png`,fullPage:true});
 }
 await page.goto('http://127.0.0.1:8876/.qualification/integration3/browser/r-final/board/index.html');await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(700);
 results.push(await page.evaluate(()=>({kind:'board',charts:document.querySelectorAll('[_echarts_instance_]').length,overflow:document.documentElement.scrollWidth>innerWidth})));
 await page.screenshot({path:'output/playwright/theme-v3-integration/r-board-final-390.png',fullPage:true});
 return results;
}
