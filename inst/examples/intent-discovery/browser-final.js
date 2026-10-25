async(page)=>{
 let results={};
 for(const name of ['effects','components','field','vectors','fan','contours','evolution','comparison']){
  await page.goto('http://127.0.0.1:29272/rendered-final/'+name+'/index.html');
  await page.waitForFunction(()=>{const es=[...document.querySelectorAll('.visualizationintelligence.html-widget')];return es.length&&es.every(e=>{try{return VisualizationIntelligence.getChart(e.id).getModel().getSeries().length>0}catch(x){return false}})});
  await page.waitForFunction(()=>[...document.querySelectorAll('.visualizationintelligence.html-widget')].every(e=>VisualizationIntelligence.getChart(e.id).getZr().animation.isFinished()));
  results[name]=await page.evaluate(()=>[...document.querySelectorAll('.visualizationintelligence.html-widget')].map(e=>{let c=VisualizationIntelligence.getChart(e.id),o=c.getOption();return{id:e.id,instance:c.id,canvas:e.querySelectorAll('canvas').length,series:o.series.map(s=>({type:s.type,data:s.data,encode:s.encode})),dataset:o.dataset,metadata:VisualizationIntelligence.state(e.id).metadata}}));
  await page.screenshot({path:'C:/Users/Bizon/Documents/Codex/2026-10-23/task-3/capability-intelligence-1.0/'+name+'.png',fullPage:true});
 }
 return results;
}
