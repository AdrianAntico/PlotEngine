async page=>{
 await page.setViewportSize({width:390,height:780});await page.goto('http://127.0.0.1:8891');await page.waitForSelector('[_echarts_instance_]',{timeout:15000});await page.waitForTimeout(500);
 const read=()=>page.evaluate(()=>{const el=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(el),o=c.getOption();return{id:c.id,axes:o.yAxis.map(a=>({name:a.name,position:a.position})),series:o.series.map(s=>({type:s.type,axis:s.yAxisIndex,width:s.lineStyle&&s.lineStyle.width})),data:JSON.stringify(o.dataset),paper:o.backgroundColor};});
 const rows=[{step:'initial',...await read()}];
 for(const label of ['Journal theme','Custom stroke','Save and reopen']){
  await page.getByRole('button',{name:label,exact:true}).click();await page.waitForTimeout(700);rows.push({step:label,...await read()});
 }
 await page.screenshot({path:'output/playwright/visual-v2/live-r-secondary.png'});
 return rows;
}
