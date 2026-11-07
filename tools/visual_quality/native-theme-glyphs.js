() => [...document.querySelectorAll('[_echarts_instance_]')].map(e=>{
 const c=echarts.getInstanceByDom(e),o=c.getOption(),canvas=document.createElement('canvas');canvas.width=canvas.height=1;
 const ctx=canvas.getContext('2d',{willReadFrequently:true});
 function rgba(color){ctx.clearRect(0,0,1,1);ctx.fillStyle=color;ctx.fillRect(0,0,1,1);return [...ctx.getImageData(0,0,1,1).data];}
 function lum(rgb){return rgb.slice(0,3).map(v=>{v/=255;return v<=.04045?v/12.92:((v+.055)/1.055)**2.4;}).reduce((a,v,i)=>a+v*[.2126,.7152,.0722][i],0);}
 const paper=typeof o.backgroundColor==='string'?o.backgroundColor:'#ffffff',bg=rgba(paper),bgl=lum(bg);
 const text=c.getZr().storage.getDisplayList().filter(n=>n.type==='tspan'&&n.style.text&&typeof n.style.fill==='string').filter(n=>{for(let p=n;p;p=p.parent)if(p.ignore||p.invisible)return false;return n.style.opacity!==0;}).map(n=>{
  const fg=rgba(n.style.fill),alpha=(fg[3]/255)*(n.style.opacity==null?1:n.style.opacity),rgb=fg.slice(0,3).map((v,i)=>alpha*v+(1-alpha)*bg[i]),fl=lum(rgb),ratio=(Math.max(fl,bgl)+.05)/(Math.min(fl,bgl)+.05),font=n.style.font||'',size=Number((font.match(/([\d.]+)px/)||[])[1])||14,bold=/bold|[789]00/.test(font),required=size>=24||(size>=18.666&&bold)?3:4.5;
  return {text:n.style.text,fill:n.style.fill,paper,alpha,font,size,required,ratio,pass:ratio+1e-6>=required};
 });
 return {engine:c.id,canvas:[c.getWidth(),c.getHeight()],paper,text};
})
