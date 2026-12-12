async page=>{
 const results=[];
 for(const host of ['r','python'])for(const name of ['tree-nocturne','tree-studio','tree-editorial','tree-journal','parallel'])for(const width of [1200,390,320]){
  await page.setViewportSize({width,height:800});await page.goto(`http://127.0.0.1:8876/.qualification/v4/browser/after/${host}/${name}/index.html`);await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(2500);
  results.push(await page.evaluate(({host,name,width})=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption();return {host,name,width,dimensions:o.parallelAxis?.length,label:o.series[0].label,leaf:o.series[0].leaves,overflow:document.documentElement.scrollWidth>innerWidth};},{host,name,width}));
  await page.screenshot({path:`output/playwright/visual-v4/after-${host}-${name}-${width}.png`,fullPage:true});
 }
 return results;
}
