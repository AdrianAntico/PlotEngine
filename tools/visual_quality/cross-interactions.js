async page=>{
 const results=[];
 for(const host of ['r','python'])for(const width of [1200,390]){
 await page.setViewportSize({width,height:650});await page.goto('http://127.0.0.1:8876/views/'+host+'/parallel_group_None.html');await page.waitForTimeout(1000);
 const initial=await page.evaluate(()=>{let el=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(el),m=c.getModel().getComponent('parallel'),r=m.coordinateSystem.getRect(),b=el.getBoundingClientRect();window.viProbe=c;return {source:JSON.stringify(c.getOption().dataset),x:b.x+r.x,y:b.y+r.y,h:r.height};});
 await page.mouse.move(initial.x,initial.y+initial.h*.25);await page.mouse.down();await page.mouse.move(initial.x,initial.y+initial.h*.6,{steps:12});await page.mouse.up();await page.waitForTimeout(300);
 const brush=await page.evaluate(()=>window.viProbe.getModel().getComponent('parallelAxis',0).activeIntervals);
 const legend=await page.evaluate(()=>{const c=window.viProbe;return c.getZr().storage.getDisplayList().filter(x=>x.style&&x.style.text==='North').map(x=>{let r=x.getBoundingRect().clone();r.applyTransform(x.transform);return {x:r.x+r.width/2,y:r.y+r.height/2};});});
 if(legend.length){const b=await page.locator('[_echarts_instance_]').first().boundingBox();await page.mouse.click(b.x+legend[0].x,b.y+legend[0].y);}
 const selected=await page.evaluate(()=>window.viProbe.getOption().legend[0].selected);
 await page.setViewportSize({width:width===390?1200:390,height:650});await page.waitForTimeout(300);
 const after=await page.evaluate(()=>({source:JSON.stringify(window.viProbe.getOption().dataset),intervals:window.viProbe.getModel().getComponent('parallelAxis',0).activeIntervals}));
 results.push({host,width,brush,selected,unchanged:after.source===initial.source,intervalsAfterResize:after.intervals});
 await page.screenshot({path:'output/playwright/cross/'+host+'-brush-'+width+'.png'});
 }
 return results;
}