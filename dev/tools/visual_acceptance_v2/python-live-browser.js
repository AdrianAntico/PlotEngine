async page=>{
 await page.setViewportSize({width:390,height:780});await page.goto('LIVE_URL');
 await page.waitForSelector('[_echarts_instance_]',{timeout:15000});await page.waitForTimeout(300);
 const state=await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption();window.viBefore={id:c.id,data:o.dataset};return{id:c.id,axes:o.yAxis.length,paper:o.backgroundColor};});
 return state;
}
