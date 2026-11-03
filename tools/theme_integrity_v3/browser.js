async page=>{
 const results=[],errors=[];page.on('pageerror',e=>errors.push(String(e)));
 for(const host of ['r','python'])for(const family of ['surface','points','path','vectors','dates'])for(const theme of ['nocturne','studio','editorial'])for(const width of [1200,390]){
  const start=errors.length;
  await page.goto('about:blank');await page.setViewportSize({width,height:800});
  await page.goto(`http://127.0.0.1:8876/.qualification/v3/browser/${host}/${family}-${theme}/index.html`);
  try{
   await page.waitForSelector('[_echarts_instance_]',{timeout:10000});await page.waitForTimeout(700);
   const state=await page.evaluate(()=>{
    const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption();
    return {paper:o.backgroundColor,size:[c.getWidth(),c.getHeight()],types:o.series.map(s=>s.type),axes:o.zAxis3D||o.xAxis,overflow:document.documentElement.scrollWidth>innerWidth,canvas:[...document.querySelectorAll('canvas')].map(c=>[c.width,c.height])};
   });
   await page.screenshot({path:`output/playwright/theme-v3/${host}-${family}-${theme}-${width}.png`,fullPage:true});
   results.push({host,family,theme,width,...state,errors:errors.slice(start)});
  }catch(e){results.push({host,family,theme,width,failure:String(e),errors:errors.slice(start)});}
 }
 return results;
}
