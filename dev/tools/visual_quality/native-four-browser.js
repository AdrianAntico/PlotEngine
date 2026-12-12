// Run with Playwright CLI run-code after serving .qualification/cross on 8876.
async page=>{
 const results=[];const errors=[];page.on('pageerror',e=>errors.push(String(e)));
 for(const host of ['r','python'])for(const name of ['radar','calendar','tree','bar3d'])for(const design of ['nocturne','journal'])for(const width of [1200,390]){
  await page.setViewportSize({width,height:800});await page.goto('http://127.0.0.1:8876/native-after/'+host+'/'+name+'-'+design+'.html');
  await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(1500);
  await page.screenshot({path:'output/playwright/cross/native-final-'+host+'-'+name+'-'+design+'-'+width+'.png',fullPage:true});
  const state=await page.evaluate(()=>{let el=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(el);window.nativeProbe=c;window.nativeSource=JSON.stringify(c.getOption().series.map(s=>s.data));return {overflow:document.documentElement.scrollWidth>innerWidth,data:window.nativeSource};});
  let interaction=null;
  if(design==='nocturne'){
   if(name==='calendar'){
    const pt=await page.evaluate(()=>{let c=window.nativeProbe,el=c.getDom(),b=el.getBoundingClientRect(),p=c.getModel().getComponent('calendar').coordinateSystem.dataToPoint('2026-02-03');return {x:b.x+p[0],y:b.y+p[1]};});
    await page.mouse.move(pt.x,pt.y);await page.waitForTimeout(350);
    interaction=await page.evaluate(()=>({tooltip:document.body.innerText.includes('2026-02-03')&&document.body.innerText.includes('31')}));
   }else if(name==='radar'){
    const point=await page.evaluate(()=>{let c=window.nativeProbe,b=c.getDom().getBoundingClientRect(),e=c.getZr().storage.getDisplayList().find(x=>x.style&&x.style.text==='North');if(!e)return null;let r=e.getBoundingRect().clone();r.applyTransform(e.transform);return {x:b.x+r.x+r.width/2,y:b.y+r.y+r.height/2};});
    if(point)await page.mouse.click(point.x,point.y);interaction=await page.evaluate(()=>({selected:window.nativeProbe.getOption().legend[0].selected}));
   }else if(name==='tree'){
    const point=await page.evaluate(()=>{let c=window.nativeProbe,s=c.getModel().getSeriesByIndex(0),d=s.getData(),idx=d.indexOfName('North'),e=d.getItemGraphicEl(idx),r=e.getBoundingRect().clone();r.applyTransform(e.getComputedTransform());let b=c.getDom().getBoundingClientRect();window.treeExpanded=d.tree.getNodeByDataIndex(idx).isExpand;window.treeIndex=idx;return {x:b.x+r.x+r.width/2,y:b.y+r.y+r.height/2};});
    await page.mouse.click(point.x,point.y);await page.waitForTimeout(450);
    interaction=await page.evaluate(()=>({before:window.treeExpanded,after:window.nativeProbe.getModel().getSeriesByIndex(0).getData().tree.getNodeByDataIndex(window.treeIndex).isExpand}));
   }else{
    const box=await page.locator('[_echarts_instance_]').first().boundingBox();
    const before=await page.evaluate(()=>JSON.stringify(window.nativeProbe.getOption().grid3D[0].viewControl));
    await page.mouse.move(box.x+box.width*.5,box.y+box.height*.5);await page.mouse.down();await page.mouse.move(box.x+box.width*.7,box.y+box.height*.55,{steps:12});await page.mouse.up();await page.waitForTimeout(700);
    interaction={rotated:await page.evaluate(b=>JSON.stringify(window.nativeProbe.getOption().grid3D[0].viewControl)!==b,before)};
    const reset=page.getByText('Reset view',{exact:true});if(await reset.count()){await reset.click();await page.waitForTimeout(500);interaction.resetClicked=true;interaction.restored=await page.evaluate(b=>JSON.stringify(window.nativeProbe.getOption().grid3D[0].viewControl)===b,before);}
   }
  }
  const unchanged=await page.evaluate(()=>JSON.stringify(window.nativeProbe.getOption().series.map(s=>s.data))===window.nativeSource);
  results.push({host,name,design,width,overflow:state.overflow,interaction,unchanged});
 }
 return {results,errors};
}
