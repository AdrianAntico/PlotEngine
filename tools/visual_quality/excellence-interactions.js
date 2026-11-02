async page=>{
 const results=[];
 for(const provider of ['python','r'])for(const width of [1200,390]){
 await page.setViewportSize({width,height:800});await page.goto(`http://127.0.0.1:8876/views/${provider}/navigation_both.html`);await page.waitForTimeout(1000);
 const initial=await page.evaluate(()=>{let c=echarts.getInstanceByDom(document.querySelector('.visualizationintelligence')),o=c.getOption();return JSON.stringify(o.dataset);});
 async function icon(pattern){const hit=await page.evaluate(pattern=>{let el=document.querySelector('.visualizationintelligence'),c=echarts.getInstanceByDom(el),v=c.getViewOfComponentModel(c.getModel().getComponent('toolbox')),hit;v.group.traverse(e=>{if(e.type==='path'&&new RegExp(pattern,'i').test(e.__title||'')){let r=e.getBoundingRect().clone();r.applyTransform(e.getComputedTransform());let b=el.getBoundingClientRect();hit={x:b.x+r.x+r.width/2,y:b.y+r.y+r.height/2,title:e.__title};}});return hit;},pattern);if(!hit)throw Error('Missing icon '+pattern);await page.mouse.click(hit.x,hit.y);await page.waitForTimeout(180);return hit.title;}
 const r={provider,width};
 r.dataView=await icon('supplied data|^Data$');r.dataText=await page.locator('textarea').inputValue().then(t=>({hasValue:t.includes('100'),hasRole:t.includes('value'),length:t.length}));await page.getByText('Close',{exact:true}).click();
 r.magic=await icon('Bar|Bar presentation');r.bar=await page.evaluate(()=>echarts.getInstanceByDom(document.querySelector('.visualizationintelligence')).getOption().series[0].type);await icon('Restore|Reset view');
 const plot=await page.evaluate(()=>{let el=document.querySelector('.visualizationintelligence'),c=echarts.getInstanceByDom(el),b=el.getBoundingClientRect(),r=c.getModel().getComponent('grid').coordinateSystem.getRect();return {x:b.x+r.x,y:b.y+r.y,w:r.width,h:r.height};});
 await page.mouse.move(plot.x+plot.w*.4,plot.y+plot.h*.2);await page.waitForTimeout(150);r.crosshair=await page.evaluate(()=>echarts.getInstanceByDom(document.querySelector('.visualizationintelligence')).getOption().tooltip[0].axisPointer.type);
 await icon('^Zoom$|Select range');await page.mouse.move(plot.x+plot.w*.2,plot.y+plot.h*.2);await page.mouse.down();await page.mouse.move(plot.x+plot.w*.75,plot.y+plot.h*.8,{steps:12});await page.mouse.up();await page.waitForTimeout(250);
 r.zoom=await page.evaluate(()=>echarts.getInstanceByDom(document.querySelector('.visualizationintelligence')).getOption().dataZoom.map(z=>({type:z.type,start:z.start,end:z.end,x:z.xAxisIndex,y:z.yAxisIndex})));await icon('Restore|Reset view');
 await icon('Box Select');await page.mouse.move(plot.x+plot.w*.15,plot.y+plot.h*.1);await page.mouse.down();await page.mouse.move(plot.x+plot.w*.8,plot.y+plot.h*.6,{steps:10});await page.mouse.up();await page.waitForTimeout(200);
 r.brush=await page.evaluate(()=>echarts.getInstanceByDom(document.querySelector('.visualizationintelligence')).getModel().getComponent('brush').areas);await page.locator('.visualizationintelligence').screenshot({path:`output/playwright/visual-excellence/${provider}-brush-${width}.png`});await icon('Clear Selections');await icon('Restore|Reset view');r.restored=await page.evaluate(()=>echarts.getInstanceByDom(document.querySelector('.visualizationintelligence')).getOption().dataZoom.map(z=>[z.start,z.end]));
 const downloadPromise=page.waitForEvent('download',{timeout:10000});await icon('Save image');const dl=await downloadPromise;r.download=dl.suggestedFilename();
 r.unchanged=await page.evaluate(initial=>JSON.stringify(echarts.getInstanceByDom(document.querySelector('.visualizationintelligence')).getOption().dataset)===initial,initial);
 r.visual=await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('.visualizationintelligence')),s=c.getModel().getSeriesByIndex(0),d=s.getData(),meta=d.getVisual('visualMeta');return {dimension:meta?.[0]?.dimension,first:d.getItemVisual(0,'style').fill,last:d.getItemVisual(d.count()-1,'style').fill,line:s.get('lineStyle.color')};});results.push(r);
 }
 return results;
}
