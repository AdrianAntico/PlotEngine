async page=>{
 const results=[],errors=[];page.on('pageerror',e=>errors.push(String(e)));
 for(const host of ['r','python'])for(const name of ['reopened','override']){
  await page.setViewportSize({width:390,height:800});await page.goto(`http://127.0.0.1:8876/.qualification/closure/browser/lifecycle/${host}/${name}/index.html`);await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(400);
  results.push(await page.evaluate(({host,name})=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption(),s=o.series[0],f=s.label.formatter;return {host,name,background:o.backgroundColor,data:s.data,reading:typeof f==='function'?f({value:[0,0,1/3]}):f};},{host,name}));
  await page.screenshot({path:`output/playwright/closure/lifecycle-${host}-${name}.png`,fullPage:true});
 }
 return {results,errors};
}
