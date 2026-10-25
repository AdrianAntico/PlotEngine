async(page)=>{
 const result={};for(const name of ['density','trajectory']) {
 await page.goto('http://127.0.0.1:29272/owner-final/'+name+'/index.html');
 await page.waitForFunction(()=>{try{let e=document.querySelector('.visualizationintelligence.html-widget');return VisualizationIntelligence.getChart(e.id).getModel().getSeries().length>0}catch(x){return false}});
 result[name]=await page.evaluate(()=>{let e=document.querySelector('.visualizationintelligence.html-widget'),c=VisualizationIntelligence.getChart(e.id);let d=c.getModel().getSeriesByIndex(0).getData();return{points:Array.from({length:d.count()},(_,i)=>[d.get(d.mapDimension('x'),i),d.get(d.mapDimension('y'),i)]),canvas:e.querySelectorAll('canvas').length}});
 }return result;
}
