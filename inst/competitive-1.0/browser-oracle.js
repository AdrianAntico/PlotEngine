async (page) => {
const files=FILES;
const results=[];
for(const file of files){
 const errors=[],assets=[];const fail=e=>errors.push(String(e));const response=r=>{if(r.status()>=400&&!r.url().endsWith('favicon.ico'))assets.push({url:r.url(),status:r.status()});};
 page.on('pageerror',fail);page.on('response',response);
 let navigationMs=0,probeElapsedMs=0,charts=[];
 try{
  const start=Date.now();await page.goto('http://127.0.0.1:27945/gallery/'+file,{waitUntil:'load'});navigationMs=Date.now()-start;
  await page.waitForFunction(()=>window.echarts&&document.querySelector('[_echarts_instance_]'),null,{timeout:10000});
  await page.waitForTimeout(1300);probeElapsedMs=Date.now()-start;
  const collectCharts=()=>Array.from(document.querySelectorAll('[_echarts_instance_]')).map(el=>{
   const c=echarts.getInstanceByDom(el),o=c.getOption();
   const series=c.getModel().getSeries().map(m=>{const d=m.getData(),xd=d.mapDimension('x'),yd=d.mapDimension('y');
    const coord=m.coordinateSystem,xa=coord&&coord.getAxis?coord.getAxis('x'):null;
    const xs=Array.from({length:d.count()},(_,i)=>xd===undefined?null:d.get(xd,i));
    const semanticX=xs.map(v=>xa&&xa.scale.type==='ordinal'?Number(xa.scale.getLabel({value:v})):v);
    const grid=coord&&coord.master&&coord.master.getRect?coord.master.getRect():null;
    const points=coord&&coord.type==='cartesian2d'?Array.from({length:d.count()},(_,i)=>coord.dataToPoint([xs[i],d.get(yd,i)])):[];
    const display=new Set(c.getZr().storage.getDisplayList());
    const view=c.getViewOfSeriesModel(m),primitives=[];
    const point=(e,p)=>{const t=e.getComputedTransform?e.getComputedTransform():null;return t?[t[0]*p[0]+t[2]*p[1]+t[4],t[1]*p[0]+t[3]*p[1]+t[5]]:p;};
    const pairs=z=>{if(!z)return [];if(Array.isArray(z[0]))return z;const a=Array.from(z);return Array.from({length:a.length/2},(_,i)=>[a[2*i],a[2*i+1]]);};
    const capture=e=>{if(!e.shape)return;const sh=e.shape,st=e.style||{};primitives.push({type:e.type,visible:display.has(e)&&!e.ignore&&!e.invisible,opacity:st.opacity===undefined?1:st.opacity,fill:st.fill,stroke:st.stroke,lineWidth:st.lineWidth,
      segment:Number.isFinite(sh.x1)&&Number.isFinite(sh.x2)?[point(e,[sh.x1,sh.y1]),point(e,[sh.x2,sh.y2])]:[],
      points:pairs(sh.points).map(p=>point(e,p)),stackedOnPoints:pairs(sh.stackedOnPoints).map(p=>point(e,p))});};
    if(view&&view.group){capture(view.group);view.group.traverse(capture);}
    const intervalPixels={lower:[1,2,3].map((x,i)=>c.convertToPixel({seriesIndex:m.seriesIndex},[xa&&xa.type==='category'?xs[semanticX.indexOf(x)]:x,[1,2,3][i]])),upper:[1,2,3].map((x,i)=>c.convertToPixel({seriesIndex:m.seriesIndex},[xa&&xa.type==='category'?xs[semanticX.indexOf(x)]:x,[3,6,9][i]]))};
    const stackDim=d.getCalculationInfo('stackResultDimension');
    return {
    type:m.subType,name:m.name,yAxisIndex:m.option.yAxisIndex||0,coordinateSystem:m.option.coordinateSystem,
    primitives,intervalPixels,dimensions:d.dimensions,x:xs,semanticX,xType:xa?xa.type:null,gridIndex:coord&&coord.master?coord.master.model.componentIndex:null,grid,points,
    y:Array.from({length:d.count()},(_,i)=>yd===undefined?null:d.get(yd,i)),
    raw:Array.from({length:d.count()},(_,i)=>d.getRawDataItem(i)),
    smooth:m.option.smooth,showSymbol:m.option.showSymbol,areaStyle:m.option.areaStyle,
    stackedOnSeries:!!d.getCalculationInfo('stackedOnSeries'),stackResult:stackDim?Array.from({length:d.count()},(_,i)=>d.get(stackDim,i)):[],
    layout:Array.from({length:d.count()},(_,i)=>d.getItemLayout(i))};});
   return{width:c.getWidth(),height:c.getHeight(),engine:echarts.version,series,
    datasetCount:(o.dataset||[]).length,axisCount:(o.yAxis||[]).length,gridCount:(o.grid||[]).length,
    zoomCount:(o.dataZoom||[]).length,tooltipFunction:!!(o.tooltip&&o.tooltip[0]&&typeof o.tooltip[0].formatter==='function'),
    glyphCount:c.getZr().storage.getDisplayList().length,title:o.title,
    numericRawJSON:JSON.stringify(o.dataset||[])};
  });
  charts=await page.evaluate(collectCharts);
  const rawTask=file.replace('.html','').split('-').slice(1).join('-');const task=rawTask==='precision_configured'?'precision':rawTask;
  const ss=charts.flatMap(c=>c.series),eq=(a,b)=>a.length===b.length&&a.every((v,i)=>typeof v==='number'&&Number.isFinite(v)&&Number.isFinite(b[i])&&Math.abs(v-b[i])<1e-12);
  const hasY=(v)=>ss.some(s=>eq(s.y,v)&&eq(s.semanticX,[1,2,3]));let checks={paint:charts.length>0&&charts.every(c=>c.width>0&&c.height>0&&c.glyphCount>3)};
  if(['ordinary','area','mixed','multi_axis','independent','grouped','faceted','uncertainty','interactions','dashboard','callbacks'].includes(task))checks.primaryValues=hasY([2,4,6]);
  if(task==='area')checks.area=ss.some(s=>s.type==='line'&&s.smooth===true&&s.showSymbol===false&&s.primitives.some(p=>p.visible&&p.type==='ec-polygon'&&Math.abs(p.opacity-.35)<1e-12));
  if(task==='mixed')checks.mixed=ss.some(s=>s.type==='bar')&&ss.some(s=>s.type==='line')&&hasY([3,5,7]);
  if(task==='multi_axis')checks.axes=charts.some(c=>c.axisCount>=2)&&ss.some(s=>s.yAxisIndex===1&&eq(s.y,[.1,.2,.3]));
  if(task==='independent')checks.independent=ss.some(s=>s.xType==='value'&&eq(s.semanticX,[1,3,5])&&eq(s.y,[10,20,30]));
  if(task==='grouped')checks.grouped=hasY([3,5,7])&&ss.filter(s=>s.type==='line').length>=2;
  if(task==='faceted'){
    checks.faceted=(charts.length===2&&charts[0].series.some(s=>eq(s.y,[2,4,6])&&eq(s.semanticX,[1,2,3]))&&charts[1].series.some(s=>eq(s.y,[3,5,7])&&eq(s.semanticX,[1,2,3])))||
      (charts.length===1&&charts[0].gridCount>=2&&ss.some(s=>s.gridIndex===0&&eq(s.y,[2,4,6])&&eq(s.semanticX,[1,2,3]))&&ss.some(s=>s.gridIndex===1&&eq(s.y,[3,5,7])&&eq(s.semanticX,[1,2,3])));
    checks.groupIdentity=charts.length===2?
      JSON.stringify(charts[0].title).includes('North')&&JSON.stringify(charts[1].title).includes('South'):
      ss.some(s=>s.gridIndex===0&&s.name.includes('North')&&eq(s.y,[2,4,6]))&&ss.some(s=>s.gridIndex===1&&s.name.includes('South')&&eq(s.y,[3,5,7]));
  }
  if(task==='uncertainty'){
    const pointEq=(a,b)=>a&&b&&a.length===2&&b.length===2&&a.every((v,i)=>Number.isFinite(v)&&Math.abs(v-b[i])<.8);
    const contains=(points,p)=>points.some(v=>pointEq(v,p));
    const visible=s=>s.primitives.filter(p=>p.visible&&p.opacity>0);
    const intervalGeometry=cs=>cs.some(c=>c.series.some(s=>{
      const p=s.intervalPixels,pr=visible(s),lo=[1,2,3],hi=[3,6,9];
      if(s.type==='custom'){
        const endpoints=s.raw.length===3&&s.raw.every((v,i)=>Array.isArray(v)&&v[0]===i+1&&v[1]===lo[i]&&v[2]===hi[i]);
        const vertical=endpoints&&p.lower.every((l,i)=>pr.some(g=>g.segment.length===2&&((pointEq(g.segment[0],l)&&pointEq(g.segment[1],p.upper[i]))||(pointEq(g.segment[1],l)&&pointEq(g.segment[0],p.upper[i])))));
        const polygon=pr.some(g=>g.fill&&g.fill!=='none'&&g.fill!=='transparent'&&p.lower.concat(p.upper).every(v=>contains(g.points,v)));
        return vertical||polygon;
      }
      const stacks=eq(s.stackResult,hi)&&s.areaStyle!=null;
      return stacks&&pr.some(g=>g.fill&&g.fill!=='none'&&g.fill!=='transparent'&&p.upper.every(v=>contains(g.points,v))&&p.lower.every(v=>contains(g.stackedOnPoints,v)));
    }));
    checks.suppliedEndpointGeometry=intervalGeometry(charts);
    await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption();o.animation=false;for(const s of o.series){if(s.type==='custom')s.renderItem=function(){return null;};if(s.areaStyle)s.areaStyle={opacity:0};}c.setOption(o,{notMerge:true});});
    await page.waitForTimeout(100);
    checks.oracleRejectsHiddenIntervals=!intervalGeometry(await page.evaluate(collectCharts));
    if(ss.some(s=>s.type==='custom')){
      await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption();for(const s of o.series)if(s.type==='custom')s.renderItem=function(){return{type:'line',shape:{x1:0,y1:0,x2:4,y2:4},style:{stroke:'#000'}};};c.setOption(o,{notMerge:true});});
      await page.waitForTimeout(100);checks.oracleRejectsDisplacedIntervals=!intervalGeometry(await page.evaluate(collectCharts));
    }
  }
  if(task==='interactions'){
   checks.zoom=charts.some(c=>c.zoomCount>0);
   const action=await page.evaluate(()=>{const el=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(el);c.trigger('click',{componentType:'series',seriesType:'line',seriesIndex:0,dataIndex:0,value:2});c.dispatchAction({type:'dataZoom',start:10,end:90});return {clicks:window.__vi_benchmark_click||0,zoom:c.getOption().dataZoom};});
   checks.eventPlumbing=action.clicks===1;checks.actionPlumbing=!!action.zoom&&action.zoom.some(z=>Number.isFinite(z.start)&&Number.isFinite(z.end)&&z.start>=0&&z.end<=100&&z.start<z.end&&(z.start>0||z.end<100));
   await page.evaluate(()=>echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')).dispatchAction({type:'dataZoom',start:0,end:100}));await page.waitForTimeout(1100);
   const pointer=await page.evaluate(()=>{const el=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(el);const s=c.getModel().getSeries()[0],d=s.getData(),xd=d.mapDimension('x'),yd=d.mapDimension('y'),p=c.convertToPixel({seriesIndex:0},[d.get(xd,1),d.get(yd,1)]),r=el.getBoundingClientRect();window.__vi_benchmark_click=0;return{x:r.x+p[0],y:r.y+p[1]};});
   await page.mouse.click(pointer.x,pointer.y);await page.waitForTimeout(200);
   checks.pointerClick=await page.evaluate(()=>window.__vi_benchmark_click===1);
   await page.mouse.move(pointer.x,pointer.y);await page.mouse.wheel(0,-240);await page.waitForTimeout(400);
   checks.wheelZoom=await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]'));return(c.getOption().dataZoom||[]).some(z=>z.start>0||z.end<100);});
  }
  if(task==='dashboard')checks.dashboard=charts.length===2&&ss.some(s=>eq(s.y,[10,20,30])&&eq(s.semanticX,[1,3,5]));
  if(task==='callbacks'){
    checks.callback=charts.some(c=>c.tooltipFunction);
    const hover=await page.evaluate(()=>{const el=document.querySelector('[_echarts_instance_]'),c=echarts.getInstanceByDom(el),s=c.getModel().getSeries()[0],d=s.getData(),xd=d.mapDimension('x'),yd=d.mapDimension('y'),l=d.getItemLayout(1),p=l&&Number.isFinite(l.width)&&Number.isFinite(l.height)?[l.x+l.width/2,l.y+l.height/2]:c.convertToPixel({seriesIndex:0},[d.get(xd,1),d.get(yd,1)]),r=el.getBoundingClientRect();return{x:r.x+p[0],y:r.y+p[1]};});
    await page.mouse.move(hover.x,hover.y);await page.waitForTimeout(500);
    checks.tooltipOutput=await page.evaluate(()=>Array.from(document.querySelectorAll('body *')).some(e=>e.children.length===0&&e.textContent==='units: 4'&&getComputedStyle(e).visibility!=='hidden'&&getComputedStyle(e).display!=='none'&&e.getBoundingClientRect().width>0));
  }
  if(task==='precision'){
   const bits=v=>{const b=new ArrayBuffer(8),d=new DataView(b);d.setFloat64(0,v,false);return d.getBigUint64(0,false).toString(16).padStart(16,'0');};
   const expected=[1.0000000000000002,.30000000000000004,-.9999999999999999].map(bits);
   checks.binary64=ss.some(s=>eq(s.semanticX,[1,2,3])&&s.y.length===3&&s.y.every((v,i)=>typeof v==='number'&&bits(v)===expected[i]));
  }
  if(task==='advanced')checks.polar=ss.some(s=>s.type==='bar'&&s.coordinateSystem==='polar');
  results.push({file,navigationMs,probeElapsedMs,checks,pass:Object.values(checks).every(Boolean)&&errors.length===0&&assets.length===0,charts,errors,assets});
 }catch(e){results.push({file,pass:false,error:String(e),errors,assets,charts});}
 page.off('pageerror',fail);page.off('response',response);
}
return results;
}