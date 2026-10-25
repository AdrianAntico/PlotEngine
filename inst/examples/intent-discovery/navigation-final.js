async(page)=>{
 await page.goto('http://127.0.0.1:29272/rendered-final/evolution/index.html');
 await page.getByRole('button',{name:'Next supplied frame',exact:true}).waitFor();
 const read=()=>page.evaluate(()=>{let e=document.querySelector('.visualizationintelligence.html-widget'),c=VisualizationIntelligence.getChart(e.id);return{id:c.id,values:c.getOption().series[3].data,metadata:VisualizationIntelligence.state(e.id).metadata}});
 const first=await read();await page.getByRole('button',{name:'Next supplied frame',exact:true}).click();
 await page.waitForFunction(()=>document.querySelector('[role=status]').textContent.includes('time=3'));
 const next=await read();
 return{checks:{same_instance:first.id===next.id,initial_components:JSON.stringify(first.values[3].slice(2))==='[0.2,0.3,0.5]',next_components:JSON.stringify(next.values[3].slice(2))==='[0.3,0.3,0.4]',exact_time:JSON.stringify(next.metadata.frame.key.time)==='[3]'},first,next};
}
