// Actual native browser acceptance: inject CASES, BASE_URL and SCREENSHOT_DIR.
async page => {
 const cases=CASES;
 const out=[];await page.evaluate(()=>window.__unused=0).catch(()=>{});
 for(const item of cases){
  await page.setViewportSize({width:1100,height:850});await page.goto(BASE_URL+item.path);
  await page.waitForFunction(()=>document.querySelector('[_echarts_instance_]')&&PlotEngine.state(document.querySelector('[_echarts_instance_]').id)?.stage==='render_finished');
  await page.evaluate(()=>{const e=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(e);window.__case={engine:c.id,finished:0,data:null};c.on('finished',()=>__case.finished++);});
  for(const width of [1100,768,390,1100]){
   const old=await page.evaluate(()=>({width:innerWidth,finished:__case.finished}));
   await page.setViewportSize({width,height:850});
   if(old.width!==width)await page.waitForFunction(old=>__case.finished>old,old.finished);
   await page.waitForFunction(()=>{const e=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(e);return Math.abs(c.getWidth()-e.clientWidth)<1;});
   await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))));
   const row=await page.evaluate(({name,kind,width})=>{
    const e=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(e),m=c.getModel(),o=c.getOption();
    const bits=[];function values(v){if(typeof v==='number'){const b=new ArrayBuffer(8),d=new DataView(b);d.setFloat64(0,v);bits.push(Array.from(new Uint8Array(b)).map(x=>x.toString(16).padStart(2,'0')).join(''));}else if(Array.isArray(v))v.forEach(values);else if(v&&typeof v==='object')Object.values(v).forEach(values);}
    values(o.series.map(s=>s.data));values(o.dataset?.map(d=>d.source));
    const data=JSON.stringify(bits);if(__case.data==null)__case.data=data;else if(__case.data!==data)throw Error(name+' changed supplied values on resize');
    if(c.id!==__case.engine)throw Error(name+' replaced engine');
    const row={name,width,engine:c.id,nativeNumbers:bits.length,finished:__case.finished,overflow:document.documentElement.scrollWidth>innerWidth};
    if(row.overflow)throw Error(name+' horizontal overflow');
    if(kind.startsWith('vectors')){const r=m.getComponent('grid').coordinateSystem.getRect();row.plot={x:r.x,y:r.y,width:r.width,height:r.height};if(r.x<-.5||r.y<-.5||r.x+r.width>c.getWidth()+.5||r.y+r.height>c.getHeight()+.5)throw Error(name+' plot escaped canvas');row.pixelsPerXUnit=Math.abs(c.convertToPixel({xAxisIndex:0},1)-c.convertToPixel({xAxisIndex:0},0));row.pixelsPerYUnit=Math.abs(c.convertToPixel({yAxisIndex:0},1)-c.convertToPixel({yAxisIndex:0},0));if(kind==='vectors-equal'&&Math.abs(row.pixelsPerXUnit-row.pixelsPerYUnit)>1e-6)throw Error(name+' unequal screen units');}
    if(kind==='labels'){
     row.labels=[];m.getSeries().forEach(s=>{const d=s.getData();d.eachItemGraphicEl(mark=>{const label=mark.getTextContent();if(!label||label.ignore)return;label.getComputedTransform();const r=label.getBoundingRect(),p=label.transformCoordToGlobal(r.x,r.y);row.labels.push({text:label.style.text,x:p[0],y:p[1],width:r.width,height:r.height});if(p[0]<-.5||p[1]<-.5||p[0]+r.width>c.getWidth()+.5||p[1]+r.height>c.getHeight()+.5)throw Error(name+' label escaped canvas');});});
     row.tooltipColumns=o.series.map(s=>s.encode.tooltip);if(!row.tooltipColumns.every(v=>v?.includes('caption')))throw Error(name+' full label unavailable on default hover');
    }
    if(kind.endsWith('3D')){
     const title=m.getComponent('title'),view=c.getViewOfComponentModel(title),b=e.querySelector('.vi-spatial-reset').getBoundingClientRect(),er=e.getBoundingClientRect();row.title=[];row.button={x:b.x-er.x,y:b.y-er.y,width:b.width,height:b.height};
     view.group.traverse(n=>{if(n.type!=='text')return;n.getComputedTransform();const r=n.getBoundingRect(),p=n.transformCoordToGlobal(r.x,r.y);row.title.push({x:p[0],y:p[1],width:r.width,height:r.height});if(p[0]<-.5||p[0]+r.width>c.getWidth()+.5)throw Error(name+' heading clipped');if(p[0]<row.button.x+b.width&&p[0]+r.width>row.button.x&&p[1]<row.button.y+b.height&&p[1]+r.height>row.button.y)throw Error(name+' heading intersects Reset');});
     row.gridTop=m.getComponent('grid3D').option.top;row.headerBottom=e._viSpatialHeaderBottom;
     if(width<=700&&row.gridTop<row.headerBottom)throw Error(name+' scene intersects heading');
    }
    return row;
   },{...item,width});out.push(row);await page.evaluate(out=>window.__focusedResults=out,out);
   if(width===390)await page.screenshot({path:SCREENSHOT_DIR+'/'+item.name+'-verified-390.png',fullPage:true});
  }
 }
 return out;
}