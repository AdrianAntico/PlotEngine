async page=>{
 const out=[],errors=[];page.on('pageerror',e=>errors.push(String(e)));
 for(const host of ['r','python']){
  await page.setViewportSize({width:390,height:800});await page.goto(`http://127.0.0.1:8876/.qualification/v4/browser/after/${host}/tree-editorial/index.html`);await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(1500);
  const read=()=>page.evaluate(()=>{const el=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(el),s=c.getModel().getSeriesByIndex(0),d=s.getData();let index=0;for(let i=0;i<d.count();i++)if(d.getName(i)==='Northern operations')index=i;const g=d.getItemGraphicEl(index),p=g.transformCoordToGlobal(0,0),r=el.getBoundingClientRect();return {id:c.id,index,point:[r.x+p[0],r.y+p[1]],expanded:d.tree.getNodeByDataIndex(index).isExpand,data:JSON.stringify(c.getOption().series[0].data)};});
  const before=await read();await page.mouse.click(...before.point);await page.waitForTimeout(700);const after=await read();await page.mouse.click(...after.point);await page.waitForTimeout(700);const restored=await read();out.push({host,kind:'tree-click',toggled:before.expanded!==after.expanded,restored:before.expanded===restored.expanded,sameInstance:before.id===restored.id,dataUnchanged:before.data===restored.data});
 }
 for(const host of ['r','python','autoplots'])for(const width of [1200,768,390,320]){
  await page.setViewportSize({width,height:800});await page.goto('http://127.0.0.1:8876/.qualification/v4/browser/'+(host==='autoplots'?'autoplots/parallel-dark.html':host+'/parallel-comparison.html'));await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(3000);await page.screenshot({path:`output/playwright/visual-v4/complete-${host}-parallel-${width}.png`,fullPage:true});
 }
 return {out,errors};
}
