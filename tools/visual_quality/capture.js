async (page) => {
 const q=new URL(page.url()).searchParams,provider=q.get('provider')||'python-after';
 const families=(q.get('families')||'lines,bars,areas,points,pie').split(','); const records=[];
 for(const width of [1200,390]) for(const family of families){
  await page.goto('about:blank');await page.setViewportSize({width,height:800});const errors=[];const listener=e=>errors.push(String(e));page.on('pageerror',listener);
  await page.goto(`http://127.0.0.1:8875/views/${provider}/${family}.html`);await page.waitForTimeout(1800);
  const selector=provider==='autoplots'?'.echarts4r':'.visualizationintelligence';
  await page.locator(selector).first().screenshot({path:`output/playwright/visual-quality/${provider}-${family}-${width}.png`});
  const reading=await page.evaluate((selector)=>{const el=document.querySelector(selector),c=echarts.getInstanceByDom(el),o=c.getOption();return {science:{dataset:o.dataset,series:(o.series||[]).map(s=>({id:s.id,type:s.type,data:s.data,encode:s.encode}))},title:o.title,grid:o.grid,aria:o.aria,overflow:document.documentElement.scrollWidth>innerWidth};},selector);
  page.off('pageerror',listener);records.push({provider,family,width,errors,reading});
 }
 return records;
}
