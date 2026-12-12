async page=>{const jobs=CASES;const rows=[];for(const job of jobs){

 await page.setViewportSize({width:1280,height:800});await page.mouse.move(1,1);
 const response=await page.goto(job.url);if(!response.ok())throw Error('missing actual export '+job.id);
 await page.waitForFunction(()=>{const es=[...document.querySelectorAll('[_echarts_instance_]')].filter(e=>e.getBoundingClientRect().width>2&&e.getBoundingClientRect().height>2);return es.length&&es.every(e=>window.PlotEngine?.state(e.id)?.stage==='render_finished');},null,{timeout:30000});
 const initial=await page.evaluate(()=>{window.__captureBits=()=>{const b=new ArrayBuffer(8),d=new DataView(b);const cv=v=>{if(typeof v==='number'){d.setFloat64(0,v);return d.getBigUint64(0).toString(16);}if(Array.isArray(v)||ArrayBuffer.isView(v))return Array.from(v,cv);if(v&&typeof v==='object')return Object.fromEntries(Object.entries(v).map(([k,x])=>[k,cv(x)]));return v;};return [...document.querySelectorAll('[_echarts_instance_]')].filter(e=>e.getBoundingClientRect().width>2).map(e=>{const c=echarts.getInstanceByDom(e);return {engine:c.id,data:c.getModel().getSeries().map(s=>{const d=s.getData();return Array.from({length:d.count()},(_,i)=>cv(d.getRawDataItem(i)));})};});};window.__captureInitial=JSON.stringify(__captureBits());const rects=[...document.querySelectorAll('[_echarts_instance_],button,select,.vi-frame-controls')].map(e=>e.getBoundingClientRect()).filter(r=>r.width>1&&r.height>1);return {height:Math.ceil(Math.max(...rects.map(r=>r.bottom))+16),native:__captureBits().map(x=>({engine:x.engine,series:x.data.map(d=>d.length)}))};});
 const height=Math.max(320,Math.min(3200,initial.height));// Keep the native viewport stable; clip the browser capture instead of
 // starting an unrelated responsive lifecycle merely to trim whitespace.
 await page.waitForFunction(()=>[...document.querySelectorAll('[_echarts_instance_]')].filter(e=>e.getBoundingClientRect().width>2).every(e=>Math.abs(echarts.getInstanceByDom(e).getWidth()-e.getBoundingClientRect().width)<2&&PlotEngine.state(e.id)?.stage==='render_finished'));
 const proof=await page.evaluate(()=>{if(JSON.stringify(__captureBits())!==__captureInitial)throw Error('capture resize changed data or engines');if(document.documentElement.scrollWidth>innerWidth+1)throw Error('capture has horizontal overflow');return {viewport:[innerWidth,innerHeight],scroll:document.documentElement.scrollWidth,stage:[...document.querySelectorAll('[_echarts_instance_]')].filter(e=>e.getBoundingClientRect().width>2).map(e=>PlotEngine.state(e.id).stage)};});
 await page.waitForFunction(()=>[...document.querySelectorAll('[_echarts_instance_]')].filter(e=>e.getBoundingClientRect().width>2).every(e=>{const c=echarts.getInstanceByDom(e);return PlotEngine.state(e.id)?.stage==='render_finished'&&c.getZr().animation.isFinished()&&!c.getZr()._needsRefresh&&!c.getZr()._needsRefreshHover;}));
 if(job.id==='calendar-advanced'){proof.calendarCells=await page.evaluate(()=>[...document.querySelectorAll('[_echarts_instance_]')].map(e=>{const c=echarts.getInstanceByDom(e),m=c.getModel().getComponent('calendar');return m&&[m.coordinateSystem.getCellWidth(),m.coordinateSystem.getCellHeight()];}));if(proof.calendarCells.some(v=>!v||v[0]!==18||v[1]!==18))throw Error('explicit native calendar cell size not rendered');}
 proof.nativeReading=await page.evaluate(()=>[...document.querySelectorAll('[_echarts_instance_]')].filter(e=>e.getBoundingClientRect().width>2).map(e=>{
  const c=echarts.getInstanceByDom(e),m=c.getModel(),g=m.getComponent('grid');let endpoints=0;
  const rect=n=>{let r=n.getBoundingRect().clone(),t=n.getComputedTransform();if(t)r.applyTransform(t);return r;};
  if(g&&!g.get('viLayoutOwned'))m.getSeries().forEach(s=>{if(s.subType==='line'&&s.get('endLabel.show')){const n=c.getViewOfSeriesModel(s)._endLabel;if(n&&!n.ignore&&!n.invisible){const r=rect(n);if(r.x<0||r.x+r.width>c.getWidth()+.5)throw Error('endpoint label clipped: '+s.name);endpoints++;}}});
  for(const series of m.getSeries())if(series.subType==='treemap'&&series.get('label.backgroundColor'))throw Error('generated Treemap label plate hides native tile');
  return {endpointsInside:endpoints};
 }));
 const themeGlyphs=job.theme_builtin?await page.evaluate(NATIVE_THEME_PROBE):null;
 if(themeGlyphs&&themeGlyphs.some(c=>c.text.some(t=>!t.pass)))throw Error('rendered theme glyph contrast '+JSON.stringify({id:job.id,language:job.language,failed:themeGlyphs.flatMap(c=>c.text.filter(t=>!t.pass))}));
 proof.themeGlyphs=themeGlyphs;
 await page.screenshot({path:job.image,clip:{x:0,y:0,width:1280,height}});proof.captureRect=[1280,height];rows.push({...job,...proof,native:initial.native,exactResizeBits:true});
 }return rows;}
