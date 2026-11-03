async page=>{
 const results=[],errors=[];page.on('pageerror',e=>errors.push(String(e)));
 for(const host of ['r','python'])for(const width of [1200,390]){
  await page.setViewportSize({width,height:800});await page.goto(`http://127.0.0.1:8876/.qualification/closure/browser/final/${host}/heat-precision/index.html`);await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(600);
  const result=await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),s=c.getOption().series[0],f=s.label.formatter;const values=[1/3,0.1+0.2,1e12,1e-10,-1/7,-0,5e-324,null];return {labels:values.map(v=>f({value:[0,0,v]})),data:s.data,point:c.convertToPixel({seriesIndex:0},[0,0])};});
  await page.screenshot({path:`output/playwright/closure/after-${host}-heat-precision-${width}.png`,fullPage:true});
  const box=await page.locator('[_echarts_instance_]').boundingBox();await page.mouse.move(box.x+result.point[0],box.y+result.point[1]);await page.waitForTimeout(300);
  result.tooltip=await page.locator('body').innerText();results.push({host,width,...result});
  await page.screenshot({path:`output/playwright/closure/hover-${host}-${width}.png`,fullPage:true});
 }
 for(const width of [1200,390]){
  await page.setViewportSize({width,height:800});await page.goto('http://127.0.0.1:8876/.qualification/closure/browser/autoplots/index.html');await page.waitForTimeout(1500);await page.screenshot({path:`output/playwright/closure/autoplots-heat-${width}.png`,fullPage:true});
  results.push(await page.evaluate(()=>{const node=document.querySelector('[_echarts_instance_]');if(!node)return {autoplots:'no chart'};const o=echarts.getInstanceByDom(node).getOption();return {autoplots:true,data:o.series.map(s=>s.data),labels:o.series.map(s=>s.label)};}));
 }
 return {results,errors};
}
