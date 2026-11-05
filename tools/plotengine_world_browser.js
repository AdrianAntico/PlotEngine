async page => {
const reports=[];
for(const {language,url,source_sha256} of CASES){
 await page.setViewportSize({width:1140,height:800});await page.goto(url);
 await page.waitForFunction(()=>{const walk=w=>{let a=[];if(w.echarts)for(const e of w.document.querySelectorAll('[_echarts_instance_]')){const c=w.echarts.getInstanceByDom(e);if(c?.getModel()?.getSeries()?.length)a.push(c);}for(const f of w.document.querySelectorAll('iframe'))a=a.concat(walk(f.contentWindow));return a;};window.__world=walk(window);return __world.length===2;},null,{timeout:30000});
 await page.evaluate(()=>{window.__wp={ids:__world.map(c=>c.id),events:[[],[]],marker:[0,0]};__world.forEach((c,i)=>c.on('finished',()=>__wp.events[i].push({width:c.getWidth(),viewport:innerWidth,values:Array.from({length:c.getModel().getSeries()[0].getData().count()},(_,n)=>c.getModel().getSeries()[0].getData().get(c.getModel().getSeries()[0].getData().mapDimension('y'),n))})));});
 const snapshot=async(label,values,selected=false)=>{
  await page.waitForFunction(expected=>__wp.events.every((a,i)=>a.slice(__wp.marker[i]).some(e=>JSON.stringify(e.values)===JSON.stringify(expected[i])))&&__world.every((c,i)=>{const d=c.getModel().getSeries()[0].getData();return d.count()===3&&expected[i].every((v,n)=>Object.is(d.get(c.getModel().getSeries()[0].getData().mapDimension('y'),n),v));}),values,{timeout:20000});
  const p=await page.evaluate(({label,selected})=>{const ids=__world.map(c=>c.id);if(JSON.stringify(ids)!==JSON.stringify(__wp.ids))throw Error('engine changed');const roots=__world.map(c=>c.getModel().getSeries()[0].isSelected(1));if(selected&&!roots.every(Boolean))throw Error('linked B selection absent');__wp.marker=__wp.events.map(a=>a.length);return{label,ids,roots,rows:__world.map(c=>{const d=c.getModel().getSeries()[0].getData();return Array.from({length:d.count()},(_,n)=>d.getRawDataItem(n));}),overflow:document.documentElement.scrollWidth>innerWidth};},{label,selected});
  if(p.overflow)throw Error('horizontal overflow');reports.push({language,source_sha256,...p});await page.screenshot({path:OUT+'/world-'+language+'-'+label+'.png',fullPage:true});
 };
 await page.setViewportSize({width:1100,height:800});await page.waitForFunction(()=>__wp.events.every(a=>a.some(e=>e.viewport===1100)));
 await snapshot('initial',[[5,8,6],[4,7,7]]);
 const point=await page.evaluate(()=>{const c=__world[0],p=c.convertToPixel({seriesIndex:0},['B',8]);let r=c.getDom().getBoundingClientRect(),x=r.x+p[0],y=r.y+p[1],w=c.getDom().ownerDocument.defaultView;while(w!==window&&w.frameElement){const f=w.frameElement.getBoundingClientRect();x+=f.x;y+=f.y;w=w.parent;}return{x,y};});await page.mouse.click(point.x,point.y);
 await page.waitForFunction(()=>__world.every(c=>c.getModel().getSeries()[0].isSelected(1)),null,{timeout:10000});
 await page.getByRole('button',{name:'Next supplied frame',exact:true}).first().click();await snapshot('next',[[7,9,5],[6,8,6]],true);
 await page.getByRole('button',{name:'Next supplied frame',exact:true}).first().click();await snapshot('third',[[9,10,7],[8,9,8]],true);
 await page.getByRole('button',{name:'Previous supplied frame',exact:true}).first().click();await snapshot('reverse',[[7,9,5],[6,8,6]],true);
 await page.getByRole('combobox',{name:'Supplied scenario',exact:true}).first().selectOption({label:'scenario=alternative'});await snapshot('scenario',[[6,8,7],[7,7,8]],true);
 await page.getByRole('button',{name:'Next supplied frame',exact:true}).first().click();await snapshot('alternative-next',[[7,9,8],[8,8,9]],true);
 await page.getByRole('button',{name:'Rewind to the first supplied frame in this scenario',exact:true}).first().click();await snapshot('rewind',[[4,7,5],[5,6,6]],true);
 await page.getByRole('button',{name:'Play or pause supplied frames',exact:true}).first().click();await page.waitForFunction(()=>__world[0].getModel().getSeries()[0].getData().get(__world[0].getModel().getSeries()[0].getData().mapDimension('y'),0)===6,null,{timeout:5000});await page.getByRole('button',{name:'Play or pause supplied frames',exact:true}).first().click();await snapshot('pause',[[6,8,7],[7,7,8]],true);
 for(const width of [390,1140]){await page.setViewportSize({width,height:800});await page.waitForFunction(w=>__wp.events.every(a=>a.some(e=>e.viewport===w)),width,{timeout:20000});await snapshot('width-'+width,[[6,8,7],[7,7,8]],true);}
}
await page.evaluate(r=>window.__worldResult=r,reports);
}