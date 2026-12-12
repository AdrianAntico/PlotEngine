// Run with the maintained Playwright CLI: run-code of this async function.
// Reads actual native models and glyphs; a finished event alone is insufficient.
async page => {
  const base=process.env.PE_PRODUCT_BASE || 'http://127.0.0.1:58872/stress-python-4';
  const output=process.env.PE_PRODUCT_EVIDENCE;
  const results=[];
  for (const dims of [[4,7],[150,7],[150,200]]) {
    await page.setViewportSize({width:1200,height:900});
    await page.goto(base+'/matrix-'+dims.join('-')+'/index.html');
    await page.waitForFunction(()=>{
      const e=document.querySelector('[_echarts_instance_]');
      return e&&PlotEngine.state(e.id).stage==='render_finished';
    });
    const initial=await page.evaluate(()=>document.querySelector('[_echarts_instance_]').getAttribute('_echarts_instance_'));
    for (const width of [1200,768,390,1200]) {
      await page.setViewportSize({width,height:900});
      await page.waitForTimeout(600); // allow native animation; never creates a paint receipt
      const r=await page.evaluate(({dims,width,initial})=>{
        const e=document.querySelector('[_echarts_instance_]'), c=echarts.getInstanceByDom(e), m=c.getModel();
        function bounds(group){const r=group.getBoundingRect().clone(),t=group.getComputedTransform();if(t)r.applyTransform(t);return {x:r.x,y:r.y,width:r.width,height:r.height};}
        const option=c.getOption(), s=m.getSeries()[0], data=s.getRawData();
        let exact=0;for(let i=0;i<data.count();i++){
          const row=data.getRawDataItem(i),v=Array.isArray(row)?row:row.value;
          const expected=i===1&&dims[0]>4?1.0000000000000002:i;
          if(v[0]===i%dims[1]&&v[1]===Math.floor(i/dims[1])&&Object.is(v[2],expected))exact++;
        }
        const sliders=m.queryComponents({mainType:'dataZoom'}).filter(z=>z.get('type')==='slider'&&z.get('show')).map(z=>({id:z.id,box:bounds(c.getViewOfComponentModel(z).group)}));
        const map=m.getComponent('visualMap'),key=map&&bounds(c.getViewOfComponentModel(map).group);
        const intersects=(a,b)=>a.x<b.x+b.width&&a.x+a.width>b.x&&a.y<b.y+b.height&&a.y+a.height>b.y;
        return {dims,width,canvas:[c.getWidth(),c.getHeight()],sameEngine:initial===e.getAttribute('_echarts_instance_'),grid:m.getComponent('grid').coordinateSystem.getRect(),exact,expected:dims[0]*dims[1],sliders,key,keyOverlap:sliders.some(s=>key&&intersects(s.box,key)),zoom:option.dataZoom.map(z=>({id:z.id,show:z.show,disabled:z.disabled,start:z.startValue,end:z.endValue})),overflow:document.documentElement.scrollWidth>innerWidth};
      },{dims,width,initial});
      if(!r.sameEngine||r.exact!==r.expected||r.overflow||r.keyOverlap)throw Error('native matrix gate '+JSON.stringify(r));
      results.push(r);
      if(output)await page.screenshot({path:output+'/matrix-'+dims.join('-')+'-'+width+'.png'});
    }
  }
  return results;
}
