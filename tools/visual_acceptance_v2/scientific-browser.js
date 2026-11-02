async page=>{
 let results=[],errors=[];page.on('pageerror',e=>errors.push(String(e)));
 for(const host of ['python','r'])for(const family of ['ternary','vectors','surfaceviews'])for(const theme of ['nocturne','journal','blueprint'])for(const width of [1200,768,390]){
  await page.goto('about:blank');const start=errors.length;
  await page.setViewportSize({width,height:800});
  await page.goto('http://127.0.0.1:8876/scientific/'+host+'/'+family+'__'+theme+'.html');
  try{
   await page.waitForSelector('[_echarts_instance_]',{timeout:5000});await page.waitForTimeout(450);
   const state=await page.evaluate(()=>({overflow:document.documentElement.scrollWidth>innerWidth,charts:[...document.querySelectorAll('[_echarts_instance_]')].map(el=>{const c=echarts.getInstanceByDom(el),o=c.getOption();return{paper:o.backgroundColor,size:[c.getWidth(),c.getHeight()],types:o.series.map(s=>s.type)};})}));
   await page.screenshot({path:'output/playwright/visual-v2/'+family+'-'+host+'-'+theme+'-'+width+'.png',fullPage:true});
   results.push({host,family,theme,width,...state,errors:errors.slice(start)});
  }catch(e){results.push({host,family,theme,width,failure:String(e),errors:errors.slice(start)});}
 }
 return results;
}
