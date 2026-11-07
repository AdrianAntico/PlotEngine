async page=>{const cases=CASES,out=[];for(const item of cases){
 await page.setViewportSize({width:1100,height:740});await page.mouse.move(1,1);await page.goto(item.url);
 const flow=item.name==='FlowGL';
 await page.waitForFunction(flow?()=>{const e=document.querySelector('[_echarts_instance_]'),c=e&&echarts.getInstanceByDom(e),s=c?.getModel()?.getSeries()[0],v=s&&c.getViewOfSeriesModel(s);return v?._particleSurface?._elapsedTime>0&&PlotEngine.state(e.id)?.render==='ready';}:()=>[...document.querySelectorAll('[_echarts_instance_]')].some(e=>PlotEngine.state(e.id)?.stage==='render_finished'),null,{timeout:30000});
 const before=await page.evaluate(()=>{
  window.bits=v=>{if(typeof v==='number'){const b=new ArrayBuffer(8),d=new DataView(b);d.setFloat64(0,v);return d.getBigUint64(0).toString(16);}if(Array.isArray(v))return v.map(bits);if(v&&typeof v==='object')return Object.fromEntries(Object.entries(v).map(([k,x])=>[k,bits(x)]));return v;};
  const e=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(e);window.nativeEngine=c;window.nativeBits=()=>JSON.stringify(c.getModel().getSeries().map(s=>{const d=s.getData();return Array.from({length:d.count()},(_,i)=>bits(d.getRawDataItem(i)));}));return {engine:c.id,bits:nativeBits(),rows:c.getModel().getSeries().map(s=>s.getData().count()),glyphs:c.getZr().storage.getDisplayList().filter(x=>!x.ignore&&!x.invisible).length};
 });
 if(!before.rows.length||before.glyphs<3)throw Error('No native drawing '+item.name);
 const height=await page.evaluate(()=>Math.ceil(document.querySelector('[_echarts_instance_]').getBoundingClientRect().bottom));
 await page.screenshot({path:OUTPUT+'/'+item.language+'-'+item.name+'-final-1100.png',clip:{x:0,y:0,width:1100,height}});
 const widths=[];
 for(const width of [390,768,1100]){
  await page.setViewportSize({width,height:740});
  await page.waitForFunction(()=>{const e=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(e);return Math.abs(c.getWidth()-e.clientWidth)<2;});
  const after=await page.evaluate(()=>{const e=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(e);return {same:c===window.nativeEngine,overflow:document.documentElement.scrollWidth-innerWidth,bits:nativeBits(),stage:PlotEngine.state(e.id).stage};});
  if(!after.same||after.overflow>1||after.bits!==before.bits)throw Error('Resize invariant '+JSON.stringify({item,after,before}));
  widths.push({width,sameEngine:after.same,overflow:after.overflow,exactBits:true,stage:after.stage});
  if(width===390){const h=await page.evaluate(()=>Math.ceil(document.querySelector('[_echarts_instance_]').getBoundingClientRect().bottom));await page.screenshot({path:OUTPUT+'/'+item.language+'-'+item.name+'-final-390.png',clip:{x:0,y:0,width,height:h}});}
 }
 const proof=await page.evaluate(()=>{const c=window.nativeEngine,s=c.getModel().getSeries()[0],view=c.getViewOfSeriesModel(s),p=view?._particleSurface;return {type:s.subType,coordinate:s.coordinateSystem?.type,stage:PlotEngine.state(c.getDom().id).stage,particle:p?{elapsed:p._elapsedTime,width:p._width,height:p._height,texture:[p.vectorFieldTexture.width,p.vectorFieldTexture.height]}:null};});
 out.push({...item,before,widths,proof});
 }return out;}