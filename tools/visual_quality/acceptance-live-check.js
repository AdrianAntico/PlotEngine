async page=>{
 const records=[];
 for(const width of [1200,390]){
  await page.setViewportSize({width,height:800});await page.goto('http://127.0.0.1:8877');await page.waitForTimeout(1800);
  const before=await page.evaluate(()=>{let c=echarts.getInstanceByDom(document.querySelector('.visualizationintelligence'));return {id:c.id,data:c.getOption().dataset.map(d=>({dimensions:d.dimensions,source:d.source}))};});
  await page.getByRole('button',{name:'Editorial theme',exact:true}).click();await page.waitForTimeout(900);
  await page.getByRole('button',{name:'Thicker line',exact:true}).click();await page.waitForTimeout(500);
  await page.getByRole('button',{name:'Save and reopen',exact:true}).click();await page.waitForTimeout(900);
  const after=await page.evaluate(()=>{let c=echarts.getInstanceByDom(document.querySelector('.visualizationintelligence')),o=c.getOption();return {id:c.id,data:o.dataset.map(d=>({dimensions:d.dimensions,source:d.source})),background:o.backgroundColor,width:o.series[0].lineStyle.width};});
  records.push({host:'r',width,remount:before.id!==after.id,dataUnchanged:JSON.stringify(before.data)===JSON.stringify(after.data),after});
  await page.screenshot({path:`output/playwright/visual-acceptance/r-live-${width}.png`});
 }
 return records;
}
