async page=>{
 const plan=await (await page.request.get('http://127.0.0.1:8876/matrix/python/plan.json')).json();let results=[];let errors=[];
 page.on('pageerror',e=>errors.push(String(e)));
 // HOST and START/END are substituted in the task runner, not in product code.
 for(const row of plan.slice(START,END))for(const width of [1200,768,390]){
  // Dispose the preceding document before resizing: a disposed GL canvas must
  // not be mistaken for an error in the next fixture.
  await page.goto('about:blank');
  const before=errors.length;
  await page.setViewportSize({width,height:800});await page.goto('http://127.0.0.1:8876/matrix/HOST/'+row.key+'.html');
  try{await page.waitForSelector('[_echarts_instance_]',{timeout:5000});await page.waitForTimeout(120);
   let metrics=await page.evaluate(()=>{let nodes=[...document.querySelectorAll('[_echarts_instance_]')];return {charts:nodes.length,overflow:document.documentElement.scrollWidth>innerWidth,chartsInfo:nodes.map(el=>{let c=echarts.getInstanceByDom(el),o=c.getOption();return {size:[c.getWidth(),c.getHeight()],series:o.series.map(s=>s.type),paper:o.backgroundColor,text:o.textStyle.color};})};});
   if(width===390&&['nocturne','journal','blueprint'].includes(row.theme))await page.screenshot({path:'output/playwright/responsive/matrix-HOST-'+row.key+'.png',fullPage:true});
   results.push({...row,width,host:'HOST',...metrics,errors:errors.slice(before)});
  }catch(e){results.push({...row,width,host:'HOST',failure:String(e),errors:errors.slice(before)});}
 }
 return results;
}
