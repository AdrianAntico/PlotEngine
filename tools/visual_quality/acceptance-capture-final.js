async (page) => {
 const records=[];
 for(const provider of ['python','r']) for(const width of [1200,390]) for(const family of ['lines','bars','areas','points','pie','heatmap','distribution','forest','surface','candles','histogram','hierarchy','network','evolution']) {
  await page.setViewportSize({width,height:800}); const errors=[];const onerr=e=>errors.push(String(e));page.on('pageerror',onerr);
  await page.goto(`http://127.0.0.1:8876/views/${provider}/${family}.html`);await page.waitForTimeout(2200);
  const selector=provider==='autoplots'?'.echarts4r':'.visualizationintelligence';
  await page.locator(selector).first().screenshot({path:`output/playwright/visual-acceptance/${provider}-${family}-${width}.png`});
  records.push(await page.evaluate(({selector,provider,width,family,errors})=>{const el=document.querySelector(selector),c=echarts.getInstanceByDom(el),o=c.getOption();return {provider,width,family,errors,height:el.clientHeight,overflow:document.documentElement.scrollWidth>innerWidth,visualMap:o.visualMap,series:o.series.map(s=>({name:s.name,type:s.type,encode:s.encode,lineStyle:s.lineStyle})),toolbox:o.toolbox};},{selector,provider,width,family,errors}));page.off('pageerror',onerr);
 }
 return records;
}
