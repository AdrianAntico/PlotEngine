async page=>{
 const results=[],errors=[];page.on('pageerror',e=>errors.push(String(e)));
 for(const host of ['r','python'])for(const name of ['heat-precision','vectors-planar','ternary','vectors-theme','ternary-advanced'])for(const width of [1200,390]){
  await page.setViewportSize({width,height:800});await page.goto(`http://127.0.0.1:8876/.qualification/closure/browser/before/${host}/${name}/index.html`);await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(1500);
  results.push(await page.evaluate(({host,name,width})=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption();return {host,name,width,overflow:document.documentElement.scrollWidth>innerWidth,title:o.title,grid:o.grid,labels:o.series.map(s=>s.label),data:o.series.map(s=>s.data),media:c.getOption().media};},{host,name,width}));
  await page.screenshot({path:`output/playwright/closure/before-${host}-${name}-${width}.png`,fullPage:true});
 }
 return {results,errors};
}
