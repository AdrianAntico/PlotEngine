async(page)=>{
const checks=[],errors=[];page.on('pageerror',e=>errors.push(e.message));
await page.goto('http://127.0.0.1:28052');await page.waitForFunction(()=>window.PlotEngine&&['bars','lines'].every(id=>document.getElementById(id)&&echarts.getInstanceByDom(document.getElementById(id))&&PlotEngine.frameState(id)?.count===6));
const result=await page.evaluate(()=>{function plain(x){if(Array.isArray(x))return x.map(plain);if(x&&typeof x==='object')return Object.fromEntries(Object.entries(x).map(([k,v])=>[k,plain(v)]));return x;}const vi=PlotEngine,id='bars',before=vi.state(id,true),widget=HTMLWidgets.find('#bars'),original=widget.renderValue,option={dataset:{source:plain(before.option.dataset[0].source),dimensions:plain(before.option.dataset[0].dimensions)},xAxis:{type:'category'},yAxis:{type:'value'},series:[{type:'bar',encode:{x:'id',y:'value'},selectedMode:'multiple',viKeyDimension:'.vi_selection_key'}]};let refused=false;
widget.renderValue=function(){throw Error('completion5 injected renderer exception');};
try{vi.updateMany([{id,option,metadata:before.metadata}]);}catch(e){refused=e.message.includes('injected');}finally{widget.renderValue=original;}
const failed=vi.state(id);vi.updateMany([{id,option,metadata:before.metadata}]);const recovered=vi.state(id);return {before,refused,failed,recovered};});
checks.push({name:'renderer exception produces failed uncertain recovery receipt',pass:result.refused&&result.failed.status==='failed'&&result.failed.metadata_status==='uncertain'&&result.failed.recovery_required});
checks.push({name:'complete recovery truthfully reports replacement identity',pass:result.recovered.status==='applied'&&!result.recovered.recovery_required&&result.recovered.chart_id!==result.before.chart_id&&result.recovered.recovery.remounted&&result.recovered.metadata_status==='current'});
await page.evaluate(()=>PlotEngine.seek('bars',6));await page.waitForFunction(()=>['bars','lines'].every(id=>PlotEngine.frameState(id).index===6));
checks.push({name:'recovered scene lifecycle still coordinates supplied scenario frames',pass:await page.evaluate(()=>['bars','lines'].every(id=>PlotEngine.state(id).metadata_status==='current'&&PlotEngine.frameState(id).navigation.time==='11'))});
return {pass:checks.every(c=>c.pass)&&!errors.length,checks,errors};
}