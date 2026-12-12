async page=>{
 const rows=[];
 for(const host of ['r','python'])for(const width of [1200,768,390]){
  await page.goto('about:blank');await page.setViewportSize({width,height:760});await page.goto('http://127.0.0.1:8876/'+host+'/parallel-comparison.html');
  await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(300);
  const state=await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption();return{size:[c.getWidth(),c.getHeight()],axes:o.parallelAxis.length,layout:o.parallel[0].layout,source:o.dataset[0].source};});
  rows.push({host,width,...state});await page.screenshot({path:'output/playwright/visual-v2/comparison-'+host+'-'+width+'.png'});
 }
 return rows;
}
