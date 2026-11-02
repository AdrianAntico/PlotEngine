async (page) => {
 const records=[];
 for(const provider of ['autoplots','r-after','python-after']) {
  await page.setViewportSize({width:1200,height:800});await page.goto(`http://127.0.0.1:8875/views/${provider}/lines.html`);await page.waitForTimeout(1000);
  const selector=provider==='autoplots'?'.echarts4r':'.visualizationintelligence';
  const xy=await page.evaluate(sel=>{const e=document.querySelector(sel),c=echarts.getInstanceByDom(e),m=c.getModel().getSeriesByIndex(0),d=m.getData(),n=Math.floor(d.count()/2),p=[c.convertToPixel({xAxisIndex:0},c.getOption().xAxis[0].type==='category'?'2026-01-19':Date.parse('2026-01-19')),c.convertToPixel({yAxisIndex:0},115.1)],b=e.getBoundingClientRect();return [b.x+p[0],b.y+p[1]]},selector);
  await page.mouse.move(xy[0],xy[1]);await page.waitForTimeout(500);await page.locator(selector).first().screenshot({path:`output/playwright/visual-quality/${provider}-tooltip-1200.png`});
  records.push({provider,tooltip:await page.locator(selector).innerText()});
 }
 for(const provider of ['r-after','python-after']) {
  await page.setViewportSize({width:390,height:800});await page.goto(`http://127.0.0.1:8875/views/${provider}/pie.html`);await page.waitForTimeout(500);
  records.push(await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('.visualizationintelligence'));const before=JSON.stringify(c.getOption().series[0].data);c.dispatchAction({type:'legendToggleSelect',name:'North'});const toggled=c.getOption().legend[0].selected.North===false;c.dispatchAction({type:'legendToggleSelect',name:'North'});return {toggled,preserved:JSON.stringify(c.getOption().series[0].data)===before,overflow:document.documentElement.scrollWidth>innerWidth}}));
 }
 return records;
}
