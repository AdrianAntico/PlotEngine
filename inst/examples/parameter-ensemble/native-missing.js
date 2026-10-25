async(page)=>{
 const errors=[];page.on('pageerror',e=>errors.push(String(e)));
 await page.goto('file:///C:/Users/Bizon/Documents/Codex/2026-10-23/task-3/parameter-ensemble/output/missing.html');
 const result=await page.evaluate(()=>{try{const c=echarts.getInstanceByDom(document.getElementById('parallel'));const d=c.getModel().getSeriesByIndex(0).getData();return {count:d.count(),dimensions:d.dimensions,values:Array.from({length:d.count()},(_,i)=>d.dimensions.map(n=>d.get(n,i))),shapes:Array.from({length:d.count()},(_,i)=>d.getItemGraphicEl(i)?.shape),source:c.getOption().dataset};}catch(e){return {error:String(e)}}});
 await page.screenshot({path:'C:/Users/Bizon/Documents/Codex/2026-10-23/task-3/parameter-ensemble/missing.png'});return {errors,result};
}