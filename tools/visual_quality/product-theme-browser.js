// Effective rendered glyph contrast on the maintained three-chart theme boards.
async page => {
 const base=process.env.PE_THEME_BASE, folder=process.env.PE_THEME_EVIDENCE;
 const names=JSON.parse(process.env.PE_THEME_NAMES), results=[];
 for(const name of names)for(const lang of ['python','r']) {
  await page.setViewportSize({width:1200,height:1000});
  await page.goto(base+'/theme-'+name+'-'+lang+'/index.html');
  await page.waitForFunction(()=>{let es=[...document.querySelectorAll('[_echarts_instance_]')];return es.length===3&&es.every(e=>PlotEngine.state(e.id).stage==='render_finished');});
  await page.waitForTimeout(600);
  const charts=await page.evaluate(()=>[...document.querySelectorAll('[_echarts_instance_]')].map(e=>{
   const c=echarts.getInstanceByDom(e),option=c.getOption(),canvas=document.createElement('canvas');canvas.width=canvas.height=1;const ctx=canvas.getContext('2d',{willReadFrequently:true});
   function rgba(color){ctx.clearRect(0,0,1,1);ctx.fillStyle=color;ctx.fillRect(0,0,1,1);return [...ctx.getImageData(0,0,1,1).data];}
   function luminance(rgb){return rgb.slice(0,3).map(v=>{v/=255;return v<=.04045?v/12.92:((v+.055)/1.055)**2.4;}).reduce((a,v,i)=>a+v*[.2126,.7152,.0722][i],0);}
   const paper=typeof option.backgroundColor==='string'?option.backgroundColor:'#ffffff',bg=rgba(paper),bgl=luminance(bg);
   const text=c.getZr().storage.getDisplayList().filter(n=>n.type==='tspan'&&n.style.text&&typeof n.style.fill==='string').filter(n=>{for(let p=n;p;p=p.parent)if(p.ignore||p.invisible)return false;return n.style.opacity!==0;}).map(n=>{
    const color=n.style.fill,fg=rgba(color),alpha=(fg[3]/255)*(n.style.opacity==null?1:n.style.opacity),effective=fg.slice(0,3).map((v,i)=>alpha*v+(1-alpha)*bg[i]),fgl=luminance(effective),ratio=(Math.max(fgl,bgl)+.05)/(Math.min(fgl,bgl)+.05),font=n.style.font||'',size=Number((font.match(/([\d.]+)px/)||[])[1])||14,bold=/bold|[789]00/.test(font),required=size>=24||(size>=18.666&&bold)?3:4.5;
    const r=n.getBoundingRect().clone(),t=n.getComputedTransform();if(t)r.applyTransform(t);
    return {text:n.style.text,color,paper,opacity:alpha,font,size,required,ratio,pass:ratio+1e-6>=required,box:{x:r.x,y:r.y,width:r.width,height:r.height}};
   });
   return {engine:e.getAttribute('_echarts_instance_'),canvas:[c.getWidth(),c.getHeight()],paper,text};
  }));
  results.push({name,lang,charts,failures:charts.flatMap(c=>c.text.filter(t=>!t.pass)),overflow:await page.evaluate(()=>document.documentElement.scrollWidth>innerWidth)});
  if(folder)await page.screenshot({path:folder+'/theme-'+name+'-'+lang+'.png',fullPage:true});
 }
 return results;
}
