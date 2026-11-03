async page=>{
 const results=[],errors=[];page.on('pageerror',e=>errors.push(String(e)));
 for(const host of ['r','python']){
  await page.setViewportSize({width:390,height:800});await page.goto(`http://127.0.0.1:8876/.qualification/v4/browser/${host}/parallel-comparison.html`);await page.waitForSelector('[_echarts_instance_]');await page.waitForTimeout(3000);
  results.push(await page.evaluate(async host=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption(),s=c.getModel().getSeriesByIndex(0),d=s.getData(),input=await(await fetch('/tools/visual_acceptance/parallel-data.json')).json(),names=Object.keys(input).slice(0,10);let mismatches=[];for(let i=0;i<input[names[0]].length;i++)for(let j=0;j<10;j++){const mapped=d.mapDimension('dim'+j);const got=d.get(mapped,i);if(got!==input[names[j]][i])mismatches.push({i,j,mapped,got,want:input[names[j]][i]});}const v=c.getViewOfSeriesModel(s),paths=[];v.group.traverse(el=>{if(el.shape?.points)paths.push({type:el.type,points:el.shape.points});});return {host,rows:d.count(),dimensions:d.dimensions,encode:o.series[0].encode,checks:input[names[0]].length*10,mismatchCount:mismatches.length,mismatches:mismatches.slice(0,12),paths:paths.slice(0,2),pathCount:paths.length,errors:[]};},host));
  await page.screenshot({path:`output/playwright/visual-v4/provenance-${host}-parallel-390.png`,fullPage:true});
 }
 return {results,errors};
}
