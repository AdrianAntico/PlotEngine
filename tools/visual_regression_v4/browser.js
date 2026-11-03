async page=>{
 const cases=[],results=[],errors=[];page.on('pageerror',e=>errors.push(String(e)));
 for(const h of ['r','python']){
  for(const w of [1200,768,390,320])for(const p of ['parallel-dense','parallel-comparison'])cases.push({name:h+'-'+p,path:h+'/'+p+'.html',width:w});
  for(const t of ['nocturne','studio','editorial','journal'])cases.push({name:h+'-dual-'+t,path:h+'/axis-'+t+'-bar.html',width:390});
  for(const [f,t] of [['ternary','journal'],['surfaceviews','nocturne'],['chord','editorial']])for(const w of [1200,390])cases.push({name:h+'-'+f,path:'scientific/'+h+'/'+f+'__'+t+'.html',width:w});
  for(const f of ['tree','network','calendar','long'])for(const w of [1200,390])cases.push({name:h+'-'+f,path:'extra-checked/'+h+'/'+f+'/index.html',width:w});
  for(const w of [1200,390])cases.push({name:h+'-nested',path:'composition/'+h+'/nested.html',width:w});
  for(const w of [1200,390])cases.push({name:h+'-surface',path:'spatial/'+h+'/surface-nocturne/index.html',width:w});
 }
 cases.push({name:'r-spatial-board',path:'spatial/r/board/index.html',width:390});
 for(const w of [1200,768,390,320])cases.push({name:'autoplots-parallel',path:'autoplots/parallel-dark.html',width:w});
 for(const item of cases){
  const start=errors.length;await page.goto('about:blank');await page.setViewportSize({width:item.width,height:800});
  await page.goto('http://127.0.0.1:8876/.qualification/v4/browser/'+item.path);
  try{
   await page.waitForSelector('[_echarts_instance_]',{timeout:8000});await page.waitForTimeout(500);
   const state=await page.evaluate(()=>({overflow:document.documentElement.scrollWidth>innerWidth,charts:[...document.querySelectorAll('[_echarts_instance_]')].map(el=>{
    const c=echarts.getInstanceByDom(el),o=c.getOption();const bounds=type=>{const m=c.getModel().getComponent(type);if(!m)return null;const v=c.getViewOfComponentModel(m);if(!v?.group)return null;const r=v.group.getBoundingRect().clone();r.applyTransform(v.group.getComputedTransform());return {x:r.x,y:r.y,width:r.width,height:r.height};};
    return {size:[c.getWidth(),c.getHeight()],paper:o.backgroundColor,types:o.series.map(s=>s.type),dimensions:o.parallelAxis?.length,axes:o.yAxis?.length,title:bounds('title'),toolbox:bounds('toolbox')};
   })}));
   await page.screenshot({path:`output/playwright/visual-v4/${item.name}-${item.width}.png`,fullPage:true});results.push({...item,...state,errors:errors.slice(start)});
  }catch(e){results.push({...item,failure:String(e),errors:errors.slice(start)});}
 }
 return results;
}
