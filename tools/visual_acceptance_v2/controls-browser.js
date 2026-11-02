async page=>{
 let results=[];
 for(const host of ['r','python']){
  await page.setViewportSize({width:390,height:750});await page.goto('http://127.0.0.1:8876/'+host+'/axis-journal-bar.html');await page.waitForSelector('[_echarts_instance_]');
  results.push(await page.evaluate(host=>{
   const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),initial=c.getOption(),data=JSON.stringify(initial.dataset);
   c.dispatchAction({type:'dataZoom',start:20,end:70});const zoom=c.getOption().dataZoom.map(z=>[z.start,z.end]);
   c.dispatchAction({type:'legendToggleSelect',name:'Volume'});const selected=c.getOption().legend[0].selected;
   c.dispatchAction({type:'restore'});const restored=c.getOption();
   return{host,zoom,selected,restoredZoom:restored.dataZoom.map(z=>[z.start,z.end]),dataUnchanged:data===JSON.stringify(restored.dataset),axes:restored.yAxis.length,exportImage:c.getDataURL({type:'png'}).startsWith('data:image/png')};
  },host));
 }
 return results;
}
