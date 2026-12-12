async page=>{
 let rows=[];
 for(const theme of ['dark','royal','chatgpt'])for(const width of [1200,768,390]){
  await page.goto('about:blank');await page.setViewportSize({width,height:760});
  await page.goto('http://127.0.0.1:8876/autoplots/parallel-'+theme+'.html');
  await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(300);
  rows.push({theme,width,...await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption();return{axes:o.parallelAxis.length,rows:o.series[0].data.length,size:[c.getWidth(),c.getHeight()]};})});
  await page.screenshot({path:'output/playwright/visual-v2/autoplots-'+theme+'-'+width+'.png'});
 }
 return rows;
}
