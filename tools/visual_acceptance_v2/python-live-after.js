async page=>{
 await page.waitForTimeout(1000);
 const state=await page.evaluate(()=>{const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')),o=c.getOption();return{id:c.id,priorId:window.viBefore.id,dataUnchanged:JSON.stringify(o.dataset)===JSON.stringify(window.viBefore.data),axes:o.yAxis.map(a=>({name:a.name,position:a.position})),width:o.series[0].lineStyle.width,paper:o.backgroundColor};});
 await page.screenshot({path:'output/playwright/visual-v2/live-python-secondary.png'});return state;
}
