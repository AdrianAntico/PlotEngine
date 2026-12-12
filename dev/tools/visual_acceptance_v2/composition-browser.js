async page=>{
 let rows=[];
 for(const host of ['python','r'])for(const mode of ['grid','tabs','sections','nested'])for(const width of [1200,768,390]){
  await page.goto('about:blank');await page.setViewportSize({width,height:900});await page.goto('http://127.0.0.1:8876/composition/'+host+'/'+mode+'.html');
  try{
   await page.waitForSelector('[_echarts_instance_]',{timeout:6000});await page.waitForTimeout(300);
   const state=await page.evaluate(()=>({overflow:document.documentElement.scrollWidth>innerWidth,charts:[...document.querySelectorAll('[_echarts_instance_]')].map(el=>{const c=echarts.getInstanceByDom(el),o=c.getOption();return{size:[c.getWidth(),c.getHeight()],axes:o.yAxis.length,paper:o.backgroundColor};})}));
   const tabs=page.getByRole('tab');let clicked=false;
   if(await tabs.count()>1){await tabs.nth(1).click();await page.waitForTimeout(250);clicked=true;}
   if(width===390)await page.screenshot({path:'output/playwright/visual-v2/composition-'+host+'-'+mode+'.png',fullPage:true});
   rows.push({host,mode,width,...state,tabClicked:clicked});
  }catch(e){rows.push({host,mode,width,error:String(e)});}
 }
 return rows;
}
